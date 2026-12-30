# Compiling one file, and a tree of them

The CLI's `build` and the generator that produces this compiler's own `src/` both work a
file at a time and decide for themselves where the Rust goes. This module is that
interface: `emit_file` and its variants return the Rust as text, and `compile_tree` maps
a source tree onto an output tree. [doc 64, The Source Beside the Crate](<../../../docs/64 - 70 - The Source Beside the Crate.md>) describes the layout the tree functions
serve.

`Emitted` is one file's result: the Rust, its source map, the lint warnings and an
optional artifact.

```voltaic
import crate.cache.{Cached, Fingerprint, Store, cache_key, decode_warnings, encode_warnings}
import crate.check.{diagnose, io_diagnostic}
import crate.literate.{clash, voltaic_text}

@derive Debug Clone
pub data Emitted
  pub r#rust   String
  pub map      String
  pub warnings (Vec Diagnostic)
  pub artifact String
```

An `Artifact` is something built beside the Rust from the same program, such as a
signature sidecar. `names` is asked before analysis, because analysis rewrites the
program, and `artifact` after it.

```voltaic
pub class Artifact
  names : &Self -> &Program -> Vec String
  artifact : &Self -> &Program -> &str -> &Path -> &str -> &[String] -> String
```

`emit_file_beside` is the whole path for one file: read, take the code out of a literate
page, parse, analyse, lint, build the artifact, and emit. `for_verifier` additionally
runs [`verifiable`](verifiable.vlt.md) before emitting. `emit_file` and `emit_file_with`
fill in defaults.

```voltaic
pub emit_file : &Path -> &str -> Result Emitted (Vec Diagnostic)
emit_file source label = ~emit_file_with source label false

pub emit_file_with : &Path -> &str -> bool -> Result Emitted (Vec Diagnostic)
emit_file_with source label for_verifier = ~emit_file_beside source label for_verifier None

pub emit_file_beside : &Path -> &str -> bool -> Option (&dyn Artifact) -> Result Emitted (Vec Diagnostic)
emit_file_beside source label for_verifier beside =
  | clash source is Some message = Err $ vec $ io_diagnostic label message
  | _                            =
    raw        = (std.fs.read_to_string source).map_err (e -> vec $ io_diagnostic label (format "cannot read {label}: {e}"))
    text       = voltaic_text source raw
    program    = (crate.edition.parse_at source (&text)).map_err (failure -> diagnose source (&text) (&failure))
    written    = beside.map_or_else Vec.new (a -> a.names (&program))
    analysis   = crate.annotate.analyse_at (&mut program) source
    propagated = crate.lint.propagation_refusals source (&text) (&program)
    | not analysis.open.is_empty! = Err $ crate.annotate.refusals source (&text) analysis.open.as_slice!
    | not propagated.is_empty!    = Err propagated
    | _                           =
      warnings = crate.lint.lint source (&text) (Some $ &program)
      artifact = beside.map_or_else String.new (a -> a.artifact (&program) (&text) source label written.as_slice!)
      | for_verifier = crate.verifiable.verifiable $ &mut program
      scope   = voltaic_emit.MethodScope.enter $ voltaic_emit.MethodTable.from_spans $ analysis.methods.as_slice!
      emitted = voltaic_emit.emit_with_map (&program) (&text) label
      drop scope
      Ok (Emitted
        r#rust: emitted.0
        map: voltaic_diag.render_map $ &emitted.1
        warnings: warnings
        artifact: artifact)
```

A `GenCache` is a [`cache`](cache.vlt.md) store with the compiler's fingerprint.
`gen_cache_dir` places it, honouring `VOLTAIC_GEN_CACHE`.

```voltaic
pub GEN_CACHE_VARIABLE : &str = "VOLTAIC_GEN_CACHE"

pub data GenCache
  store       Store
  fingerprint Fingerprint

pub GenCache.at : &Path -> Self
GenCache.at dir = GenCache
  store: Store.at dir
  fingerprint: Fingerprint.current!

pub GenCache.for_output : &Path -> Self
GenCache.for_output out = GenCache.at $ &gen_cache_dir out

pub gen_cache_dir : &Path -> PathBuf
gen_cache_dir out =
  | std.env.var_os GEN_CACHE_VARIABLE is Some dir = PathBuf.from dir
  | crate.dependency.lock_root out is Some root   = ((root.join "target").join "voltaic").join "gen"
  | std.env.var_os "XDG_CACHE_HOME" is Some dir   = (PathBuf.from dir).join "voltaic/gen"
  | std.env.var_os "HOME" is Some home            = (PathBuf.from home).join ".cache/voltaic/gen"
  | _                                             = std.env.temp_dir!.join "voltaic-gen"
```

`emit_file_cached` is `emit_file_beside` through that cache. The key covers the label,
the text, the imported templates and the upstream sidecars, and whether an artifact was
asked for. The boolean in the result says whether the cache answered.

```voltaic
pub emit_file_cached : &Path -> &str -> &GenCache -> Option (&dyn Artifact) -> Result (Emitted, bool) (Vec Diagnostic)
emit_file_cached source label cache beside =
  | clash source is Some message = Err $ vec $ io_diagnostic label message
  | _                            =
    raw  = (std.fs.read_to_string source).map_err (e -> vec $ io_diagnostic label (format "cannot read {label}: {e}"))
    text = voltaic_text source raw
    imported =
      | (voltaic_parser.parse_source $ &text) is Ok parsed = (crate.publish.import_templates (&parsed) source).text
      | (voltaic_parser.parse_source $ &text) is Err _     = String.new!
    upstream = crate.resolve.upstream_sidecars source
    tag =
      | beside.is_some! = "gen+artifact"
      | _               = "gen"
    stated = crate.edition.edition_key source
    keyed  = format "{tag} {(label.len!)} {label}{stated}{text}{imported}"
    key    = cache_key keyed upstream.as_slice! $ &cache.fingerprint
    | cache.store.get (&key) is Some hit and decode_warnings (&hit.warnings) label (&text) is Some warnings = Ok (Emitted r#rust: hit.r#rust map: hit.map warnings: warnings artifact: hit.artifact, true)
    | _                                                                                                     =
      emitted = emit_file_beside source label false beside
      entry = Cached
        r#rust: emitted.r#rust.clone!
        map: emitted.map.clone!
        warnings: encode_warnings $ &emitted.warnings
        artifact: emitted.artifact.clone!
      cache.store.put (&key) (&entry)
      Ok (emitted, false)
```

`compile_tree` emits every source under `src` to the same relative path under `out`
with the suffix `rs`, then deletes generated files whose source is gone.

```voltaic
pub compile_tree : &Path -> &Path -> Result Compiled (Vec Diagnostic)
compile_tree src out =
  mut compiled    = Compiled.default!
  mut diagnostics = Vec.new!
  it = (vlt_tree src).into_iter!
  loop
    Some rel = it.next! else break
    source = src.join (&rel)
    target = out.join (crate.literate.replace_suffix (&rel) "rs")
    label  = source.display!.to_string!
    | emit_file (&source) (&label) is Ok emitted   =
      | settle (&target) (&emitted) is Ok ()     =
        compiled.inputs.push source
        compiled.outputs.push target
      | settle (&target) (&emitted) is Err found = diagnostics.extend found
    | emit_file (&source) (&label) is Err reported = diagnostics.extend reported
  | not diagnostics.is_empty! = Err diagnostics
  | _                         =
    it1 = (orphans src out).into_iter!
    loop
      Some stale = it1.next! else break
      _dropped = (std.fs.remove_file $ &stale).ok!
      prune out $ &stale
    Ok compiled

settle : &Path -> &Emitted -> Result () (Vec Diagnostic)
settle target emitted =
  shown = target.display!.to_string!
  ((write_changed target $ &emitted.r#rust).map_err (e -> vec $ io_diagnostic (&shown) (format "cannot write {shown}: {e}")))?
  sidecar       = map_beside target
  sidecar_shown = sidecar.display!.to_string!
  ((write_changed sidecar $ &emitted.map).map_err (e -> vec $ io_diagnostic (&shown) (format "cannot write {sidecar_shown}: {e}")))?
  Ok ()
```

`write_changed` writes a file only when its content differs, so an unchanged output
keeps its modification time and Cargo does not rebuild. `differs` is the test.

```voltaic
pub map_beside : &Path -> PathBuf
map_beside target =
  mut name = target.as_os_str!.to_os_string!
  name.push ".map"
  PathBuf.from name

pub differs : &Path -> &str -> bool
differs target content = not (std.fs.read target).is_ok_and (old -> old == content.as_bytes!)

pub write_changed : &Path -> &str -> std.io.Result bool
write_changed target content =
  | not differs target content = Ok false
  | _                          =
    | target.parent! is Some dir = (std.fs.create_dir_all dir)?
    (std.fs.write target content)?
    Ok true
```

`vlt_tree` lists the sources under a directory as relative paths. `orphans` lists the
generated `.rs` files with no source and `orphan_sidecars` the sidecars with none, and
`prune` removes directories a deletion left empty.

```voltaic
pub vlt_tree : &Path -> Vec PathBuf
vlt_tree root =
  found = Vec.new!
  files = Vec.new!
  gather root ".vlt" $ &mut files
  gather root ".vlt.md" $ &mut files
  it = files.into_iter!
  loop
    Some path = it.next! else break
    | path.strip_prefix root is Ok rel = found.push rel.to_path_buf!
  found.sort!
  found

pub orphans : &Path -> &Path -> Vec PathBuf
orphans src out =
  maps = Vec.new!
  gather out ".rs.map" $ &mut maps
  maps.sort!
  found = Vec.new!
  it = maps.into_iter!
  loop
    Some map = it.next! else break
    | map.strip_prefix out is Ok rel =
      source = src.join ((rel.with_extension "").with_extension "vlt")
      | source.is_file! or (crate.literate.replace_suffix (&source) "vlt.md").is_file! = ()
      | _                                                                              =
        generated = map.with_extension ""
        skeleton  = generated.with_extension "skel.json"
        | skeleton.is_file! = found.push skeleton

        | generated.is_file! = found.push generated
        found.push map.clone!
  found

pub orphan_sidecars : &Path -> Vec PathBuf
orphan_sidecars src =
  sigs = Vec.new!
  gather src ".vlt.sig" $ &mut sigs
  gather src ".vlt.md.sig" $ &mut sigs
  sigs.sort!
  (sigs.into_iter!.filter (p -> not (p.with_extension "").is_file!)).collect!

pub prune : &Path -> &Path -> ()
prune root removed = 'done
  mut dir = removed.to_path_buf!
  loop
    | not dir.pop! =
      break

    | dir == root or not dir.starts_with root =
      break 'done ()

    | (std.fs.remove_dir $ &dir).is_err! =
      break 'done ()

gather : &Path -> &str -> &mut Vec PathBuf -> ()
gather dir suffix into =
  | std.fs.read_dir dir is Ok entries =
    it = entries.flatten!
    loop
      Some entry = it.next! else break
      path = entry.path!
      | path.file_name!.is_some_and (n -> n.to_string_lossy!.starts_with '.') = ()
      | path.is_dir!                                                          =
        gather (&path) suffix into
        ()
      | path.to_string_lossy!.ends_with suffix                                = into.push path
    ()
  | _                                 = ()
```
