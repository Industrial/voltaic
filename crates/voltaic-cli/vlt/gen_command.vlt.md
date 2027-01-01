# `voltaic gen`

`voltaic gen` builds a whole tree of sources into Rust: a source directory into an output
directory, or with `--workspace` each crate's `vlt/` into its `src/` and its `tests/` in
place. It first refreshes every sidecar, then emits every source through the driver's
cache, writing a file only when its content changes, and finally removes outputs whose
source is gone. `--check` writes nothing and fails when anything is out of date, and
`--rustfmt` formats the output and realigns its source map.

```voltaic
import std.io.Write as _
import std.process.{Command, Stdio}

import voltaic_driver.map_beside

import crate.explain_command.Skeletons
import crate.run.usage
import crate.sig_command.{built, sidecar_path}
```

`GenArgs` is the parsed command line. A `Job` is one source directory, its output
directory, and the root that diagnostics name paths from. A `Tally` counts what was
written, removed and left alone, and lists what `--check` found out of date.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data GenArgs
  pub(crate) dirs      (Option (PathBuf, PathBuf))
  pub(crate) workspace bool
  pub(crate) check     bool
  pub(crate) rustfmt   bool
  pub(crate) plain     bool
  pub(crate) json      bool

@derive Debug Clone PartialEq Eq
pub(crate) data Job
  pub(crate) src  PathBuf
  pub(crate) out  PathBuf
  pub(crate) base (Option PathBuf)

@derive Debug Clone Default PartialEq Eq
pub(crate) data Tally
  pub(crate) written   usize
  pub(crate) removed   usize
  pub(crate) unchanged usize
  pub(crate) drift     (Vec String)
```

`parse_gen_args` takes two directories, or `--workspace` and none.

```voltaic
pub(crate) parse_gen_args : &[String] -> Result GenArgs String
parse_gen_args args =
  paths : Vec PathBuf = Vec.new!
  mut parsed          = GenArgs dirs: None workspace: false check: false rustfmt: false plain: false json: false
  (args.iter!.try_for_each (arg -> gen_arg arg (&mut paths) $ &mut parsed))?
  | parsed.workspace =
    | not paths.is_empty! = Err $ "error: `gen --workspace` takes no paths; it finds the workspace above the current directory".to_string!
    | _                   = Ok parsed
  | paths.len! != 2  =
    help = usage!
    Err $ format "error: gen needs a source directory and an output directory, or --workspace\n\n{help}"
  | _                = Ok (GenArgs dirs: (Some (paths[0].clone!, paths[1].clone!)) ...parsed)

gen_arg : &String -> &mut Vec PathBuf -> &mut GenArgs -> Result () String
gen_arg arg paths parsed =
  | arg.as_str! is "--workspace"                 =
    parsed.workspace = true
    Ok ()
  | arg.as_str! is "--check"                     =
    parsed.check = true
    Ok ()
  | arg.as_str! is "--rustfmt"                   =
    parsed.rustfmt = true
    Ok ()
  | arg.as_str! is "--plain"                     =
    parsed.plain = true
    Ok ()
  | arg.as_str! is "--json"                      =
    parsed.json = true
    Ok ()
  | arg.as_str! is flag and flag.starts_with '-' =
    help = usage!
    Err $ format "error: unknown flag `{flag}`\n\n{help}"
  | arg.as_str! is path                          =
    paths.push (PathBuf.from path)
    Ok ()
```

`gen_command` runs the three passes. A source whose output already exists in place
without a `.rs.map` beside it is refused, since that file was not written by `gen`.
Warnings are printed, or with `--json` reported in the document, and any error stops the
run before outputs are removed.

```voltaic
pub(crate) gen_command : &[String] -> Result () String
gen_command args =
  parsed  = parse_gen_args args
  planned = jobs $ &parsed
  tally   = Tally.default!

  it = (&planned).into_iter!
  loop
    Some job = it.next! else break
    it1 = (voltaic_driver.vlt_tree $ &job.src).into_iter!
    loop
      Some rel = it1.next! else break
      source  = job.src.join rel
      sidecar = built $ &source
      text    = voltaic_driver.interface_text (&sidecar) (&source)
      settle (&sidecar_path (&source)) (&text) parsed.check $ &mut tally
    it1 = (voltaic_driver.orphan_sidecars $ &job.src).into_iter!
    loop
      Some stale = it1.next! else break
      sweep (&job.src) (&stale) parsed.check $ &mut tally

  diagnostics : Vec voltaic_diag.Diagnostic = Vec.new!
  warnings : Vec voltaic_diag.Diagnostic = Vec.new!
  first = planned.first!.map_or_else PathBuf.new (j -> j.out.clone!)
  cache = voltaic_driver.GenCache.for_output $ &first
  (planned.iter!.try_for_each (job -> (voltaic_driver.vlt_tree $ &job.src).iter!.try_for_each (rel -> emit_one job rel (&parsed) (&cache) (&mut diagnostics) (&mut warnings) $ &mut tally)))?
  | parsed.json and not diagnostics.is_empty! =
    mut everything = warnings.clone!
    everything.extend diagnostics.clone!
    Err $ crate.diagnostics_json.refuse (&everything) parsed.plain true
  | _                                         =
    | not warnings.is_empty! and not parsed.json =
      rendered = voltaic_diag.render (&warnings) parsed.plain
      eprint "{rendered}"

    | not diagnostics.is_empty! = Err $ voltaic_diag.render (&diagnostics) parsed.plain
    | _                         =
      each = (&planned).into_iter!
      loop
        Some job = each.next! else break
        it1 = (voltaic_driver.orphans (&job.src) (&job.out)).into_iter!
        loop
          Some stale = it1.next! else break
          sweep (&job.out) (&stale) parsed.check $ &mut tally

      | parsed.json =
        crate.diagnostics_json.show $ &crate.diagnostics_json.document_with (&warnings) "out_of_date" tally.drift.clone!
        | parsed.check and not tally.drift.is_empty! = Err $ String.new!
        | _                                          = Ok ()
      | _           = ~summary tally parsed.check
```

`emit_one` writes one source's Rust and skeleton, or records its diagnostics. A target
that exists in place with no `.rs.map` beside it is refused.

```voltaic
emit_one : &Job -> &PathBuf -> &GenArgs -> &voltaic_driver.GenCache -> &mut Vec voltaic_diag.Diagnostic -> &mut Vec voltaic_diag.Diagnostic -> &mut Tally -> Result () String
emit_one job rel parsed cache diagnostics warnings tally =
  source = job.src.join rel
  target = job.out.join (voltaic_driver.replace_suffix rel "rs")
  | job.src == job.out and target.is_file! and not (map_beside $ &target).is_file! =
    shown = target.display!.to_string!
    Err $ format "error: refusing to overwrite {shown}: it has no .rs.map beside it, so voltaic did not write it"
  | _                                                                              =
    label = shown_under (&source) $ job.base.as_deref!
    | voltaic_driver.emit_file_cached (&source) (&label) cache (Some $ &Skeletons) is Err found = diagnostics.extend found
    | voltaic_driver.emit_file_cached (&source) (&label) cache (Some $ &Skeletons) is Ok pair   =
      emitted = pair.0
      warnings.extend emitted.warnings.clone!
      (write_pair (&target) (&emitted) parsed.rustfmt parsed.check tally)?
      | not parsed.check and not emitted.artifact.is_empty! =
        skeleton = crate.explain_command.skeleton_path $ &target
        shown    = skeleton.display!.to_string!
        (voltaic_driver.write_changed (&skeleton) (&emitted.artifact)).map_err (e -> format "error: cannot write {shown}: {e}")
    Ok ()
```

`summary` prints the tally, and fails under `--check` with the list of paths that are out
of date.

```voltaic
summary : Tally -> bool -> Result () String
summary tally check =
  | not check             =
    print "gen: {tally.written} written, {tally.removed} removed, {tally.unchanged} unchanged"
    Ok ()
  | tally.drift.is_empty! =
    print "gen: up to date, {tally.unchanged} checked"
    Ok ()
  | _                     =
    count = tally.drift.len!
    indented : Vec String = (tally.drift.iter!.map (p -> format "  {p}")).collect!
    listed = indented.join "\n"
    Err $ format "error: {count} generated path(s) out of date:\n{listed}\nrun `voltaic gen` without --check to update them"
```

`jobs` is the one pair of directories given, or the workspace's jobs. `workspace_jobs`
lists a job for each crate under `crates/` that has a `vlt/` or a `tests/`.

```voltaic
pub(crate) jobs : &GenArgs -> Result (Vec Job) String
jobs parsed =
  | parsed.dirs.clone! is Some pair = Ok $ vec (Job src: pair.0 out: pair.1 base: None)
  | _                               =
    here = std.env.current_dir!.map_err (e -> format "error: cannot read the current directory: {e}")
    root = (voltaic_driver.workspace_above $ &here).ok_or_else (-> "error: --workspace found no directory holding both crates/ and Cargo.toml above this one".to_string!)
    ~workspace_jobs $ &root

pub(crate) workspace_jobs : &Path -> Result (Vec Job) String
workspace_jobs root =
  listing = root.join "crates"
  shown = listing.display!.to_string!
  entries = (std.fs.read_dir $ &listing).map_err (e -> format "error: cannot read {shown}: {e}")
  crates : Vec PathBuf = ((entries.flatten!.map (e -> e.path!)).filter (p -> p.is_dir!)).collect!
  crates.sort!
  planned = Vec.new!
  it = crates.into_iter!
  loop
    Some dir = it.next! else break
    vlt = dir.join "vlt"
    | vlt.is_dir! = planned.push (Job src: vlt out: (dir.join "src") base: (Some $ root.to_path_buf!))
    tests = dir.join "tests"
    | tests.is_dir! = planned.push (Job src: tests.clone! out: tests base: (Some $ root.to_path_buf!))
  Ok planned
```

`shown_under` names a source relative to the job's root. `write_pair` writes the Rust and
its map, through `formatted` when `--rustfmt` is on. `settle` writes a file whose content
changed, or records it under `--check`, and `sweep` removes an orphaned output.

```voltaic
shown_under : &Path -> Option (&Path) -> String
shown_under source base =
  | base is Some root and source.strip_prefix root is Ok rel = rel.display!.to_string!
  | _                                                        = source.display!.to_string!

write_pair : &Path -> &Emitted -> bool -> bool -> &mut Tally -> Result () String
write_pair target emitted rustfmt check tally =
  | not rustfmt =
    (settle target (&emitted.r#rust) check tally)?
    ~settle (&map_beside target) (&emitted.map) check tally
  | _           =
    pretty = formatted target $ &emitted.r#rust
    shown  = target.display!.to_string!
    map    = (voltaic_driver.realign (&emitted.r#rust) (&pretty) (&emitted.map)).ok_or_else (-> format "error: the map emitted for {shown} does not parse")
    (settle target (&pretty) check tally)?
    ~settle (&map_beside target) (&map) check tally

settle : &Path -> &str -> bool -> &mut Tally -> Result () String
settle target content check tally =
  | not voltaic_driver.differs target content =
    tally.unchanged += 1
    Ok ()
  | _                                         =
    shown = target.display!.to_string!
    | check =
      state =
        | target.exists! = "stale"
        | _              = "missing"
      tally.drift.push (format "{state}: {shown}")
      Ok ()
    | _     =
      ((voltaic_driver.write_changed target content).map_err (e -> format "error: cannot write {shown}: {e}"))?
      tally.written += 1
      Ok ()

sweep : &Path -> &Path -> bool -> &mut Tally -> Result () String
sweep root stale check tally =
  shown = stale.display!.to_string!
  | check =
    tally.drift.push (format "orphaned: {shown}")
    Ok ()
  | _     =
    ((std.fs.remove_file stale).map_err (e -> format "error: cannot remove {shown}: {e}"))?
    voltaic_driver.prune root stale
    tally.removed += 1
    Ok ()
```

`formatted` pipes the Rust through `rustfmt --edition 2024` in the output's directory,
so the project's `rustfmt.toml` applies.

```voltaic
formatted : &Path -> &str -> Result String String
formatted target text =
  parent = target.parent!.unwrap_or (Path.new "")
  dir =
    | parent.as_os_str!.is_empty! = Path.new "."
    | _                           = parent
  shown = target.display!.to_string!
  ((std.fs.create_dir_all dir).map_err (e -> format "error: cannot create the directory for {shown}: {e}"))?
  spawned   = ((((((Command.new "rustfmt").args (["--edition", "2024", "--emit", "stdout"])).current_dir dir).stdin Stdio.piped!).stdout Stdio.piped!).stderr Stdio.piped!).spawn!
  mut child = spawned.map_err (e -> format "error: cannot run rustfmt: {e}")
  mut pipe  = child.stdin.take!.ok_or_else (-> "error: rustfmt took no input".to_string!)
  ((pipe.write_all text.as_bytes!).map_err (e -> format "error: cannot send {shown} to rustfmt: {e}"))?
  drop pipe
  out = child.wait_with_output!.map_err (e -> format "error: rustfmt did not finish {shown}: {e}")
  | not out.status.success! =
    stderr = String.from_utf8_lossy $ &out.stderr
    Err $ format "error: rustfmt refused {shown}:\n{stderr}"
  | _                       = ~(String.from_utf8 out.stdout).map_err (e -> format "error: rustfmt wrote something other than UTF-8 for {shown}: {e}")

test "gen takes a source and an output"
  args   = vec "vlt".to_string! "src".to_string!
  parsed = (parse_gen_args $ args.as_slice!).expect "should parse"
  assert_eq parsed.dirs (Some (PathBuf.from "vlt", PathBuf.from "src"))
  assert $ not parsed.check and not parsed.rustfmt and not parsed.workspace

test "gen takes the workspace instead of paths"
  args   = vec "--workspace".to_string! "--check".to_string! "--rustfmt".to_string!
  parsed = (parse_gen_args $ args.as_slice!).expect "should parse"
  assert_eq parsed.dirs None
  assert $ parsed.workspace and parsed.check and parsed.rustfmt

test "gen refuses paths beside the workspace flag"
  args   = vec "--workspace".to_string! "vlt".to_string!
  parsed = parse_gen_args $ args.as_slice!
  assert $ parsed.unwrap_err!.contains "takes no paths"

test "gen refuses a lone directory"
  args   = vec $ "vlt".to_string!
  parsed = parse_gen_args $ args.as_slice!
  assert $ parsed.unwrap_err!.contains "needs a source directory"

test "gen refuses an unknown flag"
  args   = vec $ "--nope".to_string!
  parsed = parse_gen_args $ args.as_slice!
  assert $ parsed.unwrap_err!.contains "unknown flag"
```
