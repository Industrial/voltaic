# Compiling a directory from a build script

`compile_dir` is what a crate's `build.rs` calls: it compiles every Voltaic source in
one directory into an output directory and returns the list of inputs for
`cargo::rerun-if-changed`. Each file goes through the cache. [doc 14, Cargo Integration](<../../../docs/14 - 09 - Cargo Integration.md>) describes the
Cargo integration and [doc 15, Incremental Cache](<../../../docs/15 - 10 - Incremental Cache.md>) the cache.

`compile_dir` compiles for inclusion with `include!` and reports cache hits to nobody.

```voltaic
import crate.cache.cache_key
import crate.check.{diagnose, io_diagnostic}
import crate.literate.{clash, voltaic_text}

pub compile_dir : &Path -> &Path -> Result Compiled (Vec Diagnostic)
compile_dir src out = ~compile_dir_as src out (&Silent) true
```

A file brought in with `include!` cannot open with an inner doc comment, so
`included_text` turns a module's leading `-- !` lines into plain comments.

```voltaic
pub(crate) included_text : &str -> String
included_text text =
  out : Vec String = Vec.new!
  leading          = true
  it = text.split '\n'
  loop
    Some line = it.next! else break
    | leading and line.strip_prefix "-- !" is Some rest and (rest.is_empty! or rest.starts_with ' ') =
      out.push (plain_comment rest)
      ()
    | _                                                                                              =
      | not line.trim!.is_empty! and not line.starts_with "--" =
        leading = false
      out.push line.to_string!
  out.join "\n"

plain_comment : &str -> String
plain_comment rest =
  shown = rest.trim_start!
  | shown.is_empty!                                = "--".to_string!
  | shown.starts_with '|' or shown.starts_with '!' = format "--  {shown}"
  | _                                              = format "-- {shown}"

test "a module's documentation is a plain comment in a file that is included"
  assert_eq (included_text "-- ! # A page\n-- !\n-- ! | a table\n\nmain : ()\n-- ! kept") "-- # A page\n--\n--  | a table\n\nmain : ()\n-- ! kept"
```

`compile_file` compiles one source. It refuses a file with both a plain and a literate
twin, reads the code out of a literate page, and computes the cache key from the text,
the templates it imports and the sidecars it depends on. A hit writes the stored
outputs. A miss parses, runs [`annotate`](annotate.vlt.md), emits, writes and stores.

```voltaic
pub(crate) compile_file : &Path -> &Path -> &Store -> &Fingerprint -> bool -> Result Outcome (Vec Diagnostic)
compile_file source out store fingerprint included =
  path = source.display!.to_string!
  | clash source is Some message = Err $ vec $ io_diagnostic (&path) message
  | _                            =
    raw  = (std.fs.read_to_string source).map_err (e -> vec $ io_diagnostic (&path) (format "cannot read {path}: {e}"))
    read = voltaic_text source raw
    text =
      | included = included_text $ read
      | _        = read

    imported =
      | (voltaic_parser.parse_source $ &text) is Ok parsed = (crate.publish.import_templates (&parsed) source).text
      | (voltaic_parser.parse_source $ &text) is Err _     = String.new!
    mut upstream = crate.resolve.upstream_sidecars source
    upstream.extend (crate.provide.provided_by source)
    stated = crate.edition.edition_key source
    key    = cache_key (&format "{stated}{text}{imported}") upstream.as_slice! fingerprint
    | store.get (&key) is Some hit =
      cached = write_outputs source out (&path) $ &hit
      Ok (Outcome written: cached was_cached: true)
    | _                            =
      program    = (crate.edition.parse_at source (&text)).map_err (failure -> diagnose source text (&failure))
      analysis   = crate.annotate.analyse_at (&mut program) source
      propagated = crate.lint.propagation_refusals source (&text) (&program)
      | not analysis.open.is_empty! = Err $ crate.annotate.refusals source (&text) analysis.open.as_slice!
      | not propagated.is_empty!    = Err propagated
      | _                           =
        scope   = voltaic_emit.MethodScope.enter $ voltaic_emit.MethodTable.from_spans $ analysis.methods.as_slice!
        emitted = voltaic_emit.emit_with_map (&program) (&text) (&path)
        drop scope
        fresh = Cached
          r#rust: emitted.0
          map: voltaic_diag.render_map $ &emitted.1
          warnings: crate.cache.encode_warnings $ &[]
          artifact: String.new!

        written = write_outputs source out (&path) $ &fresh
        store.put (&key) (&fresh)
        Ok (Outcome written: written was_cached: false)
```

`Outcome` says where the Rust was written and whether the cache answered.
`write_outputs` writes the Rust and its source map under the source's stem.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data Outcome
  pub(crate) written    PathBuf
  pub(crate) was_cached bool

pub(crate) write_outputs : &Path -> &Path -> &str -> &Cached -> Result PathBuf (Vec Diagnostic)
write_outputs source out path content =
  stem   = (crate.literate.source_stem source).unwrap_or_else (-> "generated".to_string!)
  target = out.join (format "{stem}.rs")

  out_shown = out.display!.to_string!
  ((std.fs.create_dir_all out).map_err (e -> vec $ io_diagnostic path (format "cannot create {out_shown}: {e}")))?
  target_shown = target.display!.to_string!
  ((crate.compile_tree.write_changed (&target) (&content.r#rust)).map_err (e -> vec $ io_diagnostic path (format "cannot write {target_shown}: {e}")))?

  mut map_name = (target.file_name!.expect "a name").to_os_string!
  map_name.push ".map"
  sidecar       = target.with_file_name map_name
  sidecar_shown = sidecar.display!.to_string!
  ((crate.compile_tree.write_changed (&sidecar) (&content.map)).map_err (e -> vec $ io_diagnostic path (format "cannot write {sidecar_shown}: {e}")))?

  Ok target
```

`Compiled` is the result of a run. `rerun_directives` prints one directive per input.

```voltaic
@derive Debug Clone Default PartialEq Eq
pub data Compiled
  pub inputs  (Vec PathBuf)
  pub outputs (Vec PathBuf)

  pub rerun_directives : Vec String
  rerun_directives = (inputs.iter!.map (p ->
    shown = p.display!
    format "cargo::rerun-if-changed={shown}")).collect!

  pub is_empty : bool
  is_empty = inputs.is_empty!

test "names every input for cargo"
  compiled = Compiled
    inputs: vec (PathBuf.from "src/a.vlt") (PathBuf.from "src/b.vlt")
    outputs: vec (PathBuf.from "out/a.rs") (PathBuf.from "out/b.rs")
  assert_eq compiled.rerun_directives! (vec "cargo::rerun-if-changed=src/a.vlt" "cargo::rerun-if-changed=src/b.vlt")

test "an empty run asks for no reruns"
  empty      = Compiled.default!
  directives = empty.rerun_directives!
  assert directives.is_empty!
  assert empty.is_empty!
```

`vlt_in` lists a directory's sources in a stable order.

```voltaic
pub(crate) vlt_in : &Path -> Vec PathBuf
vlt_in dir =
  | std.fs.read_dir dir is Ok entries =
    found : Vec PathBuf = (((entries.filter_map Result.ok).map (e -> e.path!)).filter (p -> p.is_file! and (p.extension!.is_some_and (x -> x == "vlt") or crate.literate.is_literate p))).collect!
    found.sort!
    found
  | _                                 = Vec.new!

rust """
  #[cfg(test)]
  static NEXT: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);
"""

@cfg test
data Dir std.path.PathBuf

  @cfg test
  Self
    r#with : &str -> &[&str] -> Self
    r#with tag names =
      n   = NEXT.fetch_add 1 std.sync.atomic.Ordering.Relaxed
      pid = std.process.id!
      dir = std.env.temp_dir!.join (format "voltaic-vlt-in-{tag}-{pid}-{n}")
      .expect "should create" $ std.fs.create_dir_all $ &dir
      it = names.into_iter!
      loop
        Some name = it.next! else break
        .expect "should write" $ std.fs.write (dir.join name) "main : ()\nmain =\n  println! \\-> \"#{{1}}\"\n"
      Dir dir

@cfg test
instance Drop Dir
  drop : &mut Self -> ()
  drop it =
    _dropped = (std.fs.remove_dir_all $ &it.0).ok!

test "finds vlt files and sorts them"
  dir = Dir.r#with "sorted" (&["b.vlt", "a.vlt", "c.vlt"])
  found : Vec String = ((vlt_in $ &dir.0).iter!.map (p -> (p.file_name!.expect "a name").to_string_lossy!.to_string!)).collect!
  assert_eq found (vec "a.vlt" "b.vlt" "c.vlt")

test "ignores other extensions"
  dir = Dir.r#with "mixed" (&["keep.vlt", "skip.rs", "skip.vrs", "skip.md"])
  assert_eq (vlt_in $ &dir.0).len! 1

test "finds literate files beside vlt files"
  dir = Dir.r#with "literate" (&["b.vlt", "a.vlt.md", "README.md"])
  found : Vec String = ((vlt_in $ &dir.0).iter!.map (p -> (p.file_name!.expect "a name").to_string_lossy!.to_string!)).collect!
  assert_eq found (vec "a.vlt.md" "b.vlt")

test "yields nothing for a missing directory"
  found = vlt_in $ std.path.Path.new "/nonexistent/voltaic"
  assert $ found.is_empty!

test "yields nothing for an empty directory"
  dir   = Dir.r#with "empty" (&[])
  found = vlt_in $ &dir.0
  assert found.is_empty!
```

`compile_dir_with` takes a reporter and compiles each file as a module of its own.
`compile_included_with` takes a reporter and compiles for inclusion, as `compile_dir`
does, which is what a build script that reports its cache and brings the output in with
`include!` needs. `compile_dir_as` is the loop the entry points share; it compiles every
file before it returns, so one run reports every file's diagnostics.

```voltaic
pub compile_dir_with : &Path -> &Path -> &dyn CacheReporter -> Result Compiled (Vec Diagnostic)
compile_dir_with src out reporter = ~compile_dir_as src out reporter false

pub compile_included_with : &Path -> &Path -> &dyn CacheReporter -> Result Compiled (Vec Diagnostic)
compile_included_with src out reporter = ~compile_dir_as src out reporter true

compile_dir_as : &Path -> &Path -> &dyn CacheReporter -> bool -> Result Compiled (Vec Diagnostic)
compile_dir_as src out reporter included =
  store       = Store.new out
  fingerprint = Fingerprint.current!

  mut compiled = Compiled.default!
  mut diagnostics = Vec.new!

  it = (vlt_in src).into_iter!
  loop
    Some source = it.next! else break
    label = source.file_name!.map_or_else String.new (n -> n.to_string_lossy!.to_string!)

    | compile_file (&source) out (&store) (&fingerprint) included is Ok outcome   =
      reporter.report (&label) outcome.was_cached
      compiled.inputs.extend (crate.provide.provided_by $ &source)
      compiled.inputs.push source
      compiled.outputs.push outcome.written
    | compile_file (&source) out (&store) (&fingerprint) included is Err reported =
      reporter.report (&label) false
      diagnostics.extend reported

  | diagnostics.is_empty! = Ok compiled
  | _                     = Err diagnostics
```
