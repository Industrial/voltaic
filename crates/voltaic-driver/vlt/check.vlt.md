# `voltaic check`

Checking a file is two verdicts. The first is Voltaic's own and is immediate: parse,
analyse, lint. The second is rustc's, on the Rust the file emits, with every message
mapped back to the `.vlt`. The two are separate steps so an editor can show the first
while the second runs. [doc 12, Rustc Remapping](<../../../docs/12 - 07 - Rustc Remapping.md>) describes the remapping and [doc 99, Diagnostics Without Signatures](<../../../docs/99 - 101 - Diagnostics Without Signatures.md>) the diagnostics
Lattice adds.

`check` runs both and waits. `check_skipping` does too, unless nothing rustc reads has
changed since rustc's last clean run on the file, in which case rustc's clean verdict is
reused ([`skip`](skip.vlt.md)); the boolean says whether rustc was skipped. Under
`Skip.Verified` rustc runs on a hit as well, and a hit rustc disagrees with is an internal
error naming what the key covers.

```voltaic
import std.process.Command

import crate.compile_tree.map_beside
import crate.remap
import crate.remap.remap_file
import crate.skip.Skip

pub check : &Path -> &str -> Result CheckOutcome String
check path source =
  checked = check_skipping path source Skip.from_env!
  Ok checked.0

pub check_skipping : &Path -> &str -> Skip -> Result (CheckOutcome, bool) String
check_skipping path source skip =
  pass = provisional path source
  | pass.is_final! = Ok (CheckOutcome diagnostics: pass.diagnostics failed: pass.failed, false)
  | _              =
    diagnostics = pass.diagnostics.clone!
    key =
      | skip == Skip.Never = None
      | _                  = pass.skip_key false
    hit = key.as_deref!.is_some_and (k -> crate.skip.is_recorded path k)
    | hit and skip == Skip.Allowed = Ok (CheckOutcome diagnostics: diagnostics failed: false, true)
    | _                            =
      started     = (RustcPass.start pass)?
      mut running = started.with_key key
      verdict     = running.wait!
      | hit and (verdict.failed or not verdict.diagnostics.is_empty!) = Err $ format "internal error: rustc was skipped for {(path.display!)} on a key it disagrees with; the key covers the Rust's token stream, the compiler, `rustc --version --verbose`, rustc's arguments and {(crate.skip.SKIP_ENVIRONMENT.join ", ")}"
      | _                                                             =
        diagnostics.extend verdict.diagnostics
        Ok (CheckOutcome diagnostics: diagnostics failed: verdict.failed, false)
```

`provisional` is the first verdict. A parse failure or any refusal from
[`annotate`](annotate.vlt.md) is final, and there is nothing to give rustc. Otherwise it
returns the lint warnings and a `Ready` holding the emitted Rust and its source map.

`retired_admitted` is both verdicts with every retired spelling (`VLT0118`) let through, as
the migrator's build lets them through ([`transpile`](migrate.vlt.md)): it is how the
[`propagate`](migrate4/propagate.vlt.md) rewrite asks rustc about a 3.x file, whose
spellings the front end would otherwise refuse before rustc saw anything. It never skips
rustc.

```voltaic
pub provisional : &Path -> &str -> Provisional
provisional path source = provisional_with path source false

pub(crate) retired_admitted : &Path -> &str -> Option CheckOutcome
retired_admitted path source =
  pass = provisional_with path source true
  | pass.is_final!                     = Some (CheckOutcome diagnostics: pass.diagnostics failed: pass.failed)
  | RustcPass.start pass is Ok started =
    running = started
    (~running.wait!).ok!
  | _                                  = None

parse_for : &Path -> &str -> bool -> Result voltaic_ast.Program voltaic_parser.ParseFailure
parse_for path source retired =
  | retired = ~crate.edition.parse_at_accepting path source
  | _       = ~crate.edition.parse_at path source

provisional_with : &Path -> &str -> bool -> Provisional
provisional_with path source retired = 'done
  vlt_path = path.display!.to_string!
  program =
    | parse_for path source retired is Ok parsed   = parsed
    | parse_for path source retired is Err failure =
      break 'done Provisional
        diagnostics: diagnose path source $ &failure
        failed: true
        ready: None

  analysis = crate.annotate.analyse_at (&mut program) path
  open : Vec crate.annotate.Unresolved = (analysis.open.iter!.filter (one -> not retired or one.code != voltaic_diag.Code.RetiredSpelling)).cloned!.collect!
  | not open.is_empty! =
    break 'done Provisional
      diagnostics: crate.annotate.refusals path source open.as_slice!
      failed: true
      ready: None
  propagated = crate.lint.propagation_refusals path source (&program)
  | not retired and not propagated.is_empty! =
    break 'done Provisional diagnostics: propagated failed: true ready: None

  diagnostics = crate.lint path source (Some $ &program)
  scope   = voltaic_emit.MethodScope.enter $ voltaic_emit.MethodTable.from_spans $ analysis.methods.as_slice!
  emitted = voltaic_emit.emit_with_map (&program) source (&vlt_path)
  drop scope
  Provisional
    diagnostics: diagnostics
    failed: false
    ready: Some (Ready program: program r#rust: emitted.0 map: emitted.1 path: vlt_path source: source.to_string!)
```

A diagnostic from Lattice's own judgement is provisional: `standing` keeps it only when
rustc also failed, and `confirmed` adds rustc's diagnostics to what stands.

```voltaic
pub is_provisional : &Diagnostic -> bool
is_provisional diagnostic = diagnostic.code == DiagnosticCode.from voltaic_diag.Code.LatticeConflict

pub confirmed : &[Diagnostic] -> &CheckOutcome -> Vec Diagnostic
confirmed lattice verdict =
  found = standing lattice verdict
  found.extend (verdict.diagnostics.iter!.cloned!)
  found

pub standing : &[Diagnostic] -> &CheckOutcome -> Vec Diagnostic
standing lattice verdict = (lattice.iter!.filter (d -> verdict.failed or not is_provisional d)).cloned!.collect!
```

`Provisional` is the first verdict, `Ready` what a second verdict needs. `skip_key` is
the key rustc's verdict on it would be stored under, warm when the check may run `cargo
check` instead of rustc.

```voltaic
pub data Provisional
  pub diagnostics (Vec Diagnostic)
  pub failed      bool
  ready           (Option Ready)

  pub is_final : bool
  is_final = ready.is_none!

  pub skip_key : &Self -> bool -> Option String
  skip_key warm =
    held   = ready.as_ref!?
    source = Path.new $ &held.path
    project : Option PathBuf =
      | warm = ~cargo_project source
      | _    = None
    Some $ ~crate.skip.skip_key (&held.r#rust) source project.as_deref!

data Ready
  program voltaic_ast.Program
  r#rust  String
  map     voltaic_diag.SourceMap
  path    String
  source  String
```

A `RustcPass` is a running compiler. `start` writes the Rust to a scratch directory and
spawns `rustc`, or `cargo check` when the file belongs to a Cargo project that builds
its Voltaic in a build script. `poll` asks without blocking, `wait` blocks, and `cancel`
kills the child. `verdict` parses the JSON messages from the child's stderr and remaps
them through [`remap`](remap.vlt.md), and records a clean verdict under the key
`with_key` gave it, so the next check can skip rustc.

```voltaic
pub data RustcPass
  child   std.process.Child
  dir     ScratchDir
  vrs     String
  ready   Ready
  project (Option PathBuf)
  key     (Option String)

  pub is_cargo : bool
  is_cargo = project.is_some!

  pub label : &'static str
  label =
    | project.is_some! = "cargo check"
    | _                     = "rustc"

  pub poll : &mut Self -> Option (Result CheckOutcome String)
  poll =
    waited = child.try_wait!
    | waited is Ok None          = None
    | waited is Ok (Some status) = Some $ it.verdict status.success!
    | waited is Err e            = Some $ Err $ format "error: cannot wait for rustc: {e}"

  pub wait : &mut Self -> Result CheckOutcome String
  wait =
    status = child.wait!.map_err (e -> format "error: cannot wait for rustc: {e}")
    ~it.verdict status.success!

  pub cancel : &mut Self -> ()
  cancel =
    _killed = child.kill!.ok!
    _waited = child.wait!.ok!

  pub with_key : Self -> Option String -> Self
  with_key wanted =
    keyed = it
    keyed.key = wanted
    keyed

  verdict : &Self -> bool -> Result CheckOutcome String
  verdict succeeded =
    outcome : Result CheckOutcome String = it.verdict_of succeeded
    | &outcome is Ok found and not found.failed and found.diagnostics.is_empty! and &key is Some held = crate.skip.record (Path.new $ &ready.path) held
    outcome

  verdict_of : &Self -> bool -> Result CheckOutcome String
  verdict_of succeeded =
    stderr = (std.fs.read_to_string $ dir.path!.join "stderr").unwrap_or_default!
    messages : Vec RustcMessage = (stderr.lines!.filter_map RustcMessage.parse).collect!
    | project.as_deref! is Some root  = ~cargo_verdict (&ready) root messages.as_slice! (&stderr) succeeded
    | messages.is_empty! and not succeeded =
      trimmed = stderr.trim_end!
      Err $ format "error: rustc failed:\n{trimmed}"
    | _                                    =
      failed = messages.iter!.any RustcMessage.is_error
      diagnostics : Vec Diagnostic = (messages.iter!.map (m -> crate.mode_help.mode_help (&ready.program) (crate.typestate.state_help (&ready.program) (remap m (&ready.map) (&ready.path) (&ready.source) (&vrs) (&ready.r#rust))))).collect!
      Ok (CheckOutcome diagnostics: diagnostics failed: failed)

pub RustcPass.start : Provisional -> Result Self String
RustcPass.start pass =
  | pass.ready is Some ready = ~RustcPass.start_rustc ready
  | _                        = Err $ "error: nothing to check: the file did not reach the emitter".to_string!

pub RustcPass.start_warm : Provisional -> Result RustcPass String
RustcPass.start_warm pass =
  | pass.ready is Some ready =
    | cargo_project (Path.new $ &ready.path) is Some root = ~RustcPass.start_cargo ready root
    | _                                                   = ~RustcPass.start_rustc ready
  | _                        = Err $ "error: nothing to check: the file did not reach the emitter".to_string!

RustcPass.start_rustc : Ready -> Result RustcPass String
RustcPass.start_rustc ready =
  rustc = (rustc_path!).ok_or_else (-> "error: no rustc found. `voltaic check` compiles the generated Rust, so it needs the Rust toolchain on PATH.".to_string!)

  dir = (ScratchDir.new "check")?
  vrs      = dir.path!.join "check.vrs"
  vrs_path = vrs.display!.to_string!
  ((std.fs.write (&vrs) (&ready.r#rust)).map_err (e -> format "error: cannot write {vrs_path}: {e}"))?
  err_file = (std.fs.File.create $ dir.path!.join "stderr").map_err (e -> format "error: cannot capture rustc's output: {e}")

  rustc_shown = rustc.display!.to_string!
  mut command = Command.new $ &rustc
  command.args (["--edition", "2024", "--error-format=short", "--emit=metadata"])
  command.arg "-o"
  command.arg (dir.path!.join "check.rmeta")
  command.arg (&vrs)
  command.stdin std.process.Stdio.null!
  command.stdout std.process.Stdio.null!
  command.stderr (std.process.Stdio.from err_file)
  child = command.spawn!.map_err (e -> format "error: cannot run {rustc_shown}: {e}")
  Ok (RustcPass child: child dir: dir vrs: vrs_path ready: ready project: None key: None)

pub CARGO_CHECK_VARIABLE : &str = "VOLTAIC_CHECK_CARGO"
```

`cargo_project` finds the nearest `Cargo.toml` above a source and accepts it when its
`build.rs` calls `voltaic_driver::compile_dir`. Setting `VOLTAIC_CHECK_CARGO=0` turns
the lookup off. `cargo_verdict` keeps the messages that belong to the file checked.

```voltaic
pub cargo_project : &Path -> Option PathBuf
cargo_project source = 'done
  | std.env.var_os CARGO_CHECK_VARIABLE is Some off and off == "0" = None
  | _                                                              =
    start = source.canonicalize!.ok!
    it = start.ancestors!.skip 1
    loop
      Some dir = it.next! else break
      | not (dir.join "Cargo.toml").is_file! = ()
      | _                                    =
        script = (std.fs.read_to_string $ dir.join "build.rs").unwrap_or_default!
        | script.contains "voltaic_driver::compile_dir" =
          break 'done Some $ dir.to_path_buf!
        break 'done None
    None

RustcPass.start_cargo : Ready -> PathBuf -> Result RustcPass String
RustcPass.start_cargo ready root =
  cargo       = cargo_path!
  dir         = (ScratchDir.new "cargo-check")?
  err_file    = (std.fs.File.create $ dir.path!.join "stderr").map_err (e -> format "error: cannot capture cargo's output: {e}")
  cargo_shown = cargo.display!.to_string!
  mut command = Command.new $ &cargo
  command.args (["check", "--message-format=short", "--color=never", "--quiet"])
  command.current_dir (&root)
  command.stdin std.process.Stdio.null!
  command.stdout std.process.Stdio.null!
  command.stderr (std.process.Stdio.from err_file)
  child = command.spawn!.map_err (e -> format "error: cannot run {cargo_shown}: {e}")
  Ok (RustcPass child: child dir: dir vrs: String.new! ready: ready project: (Some root) key: None)

cargo_path : PathBuf
cargo_path =
  | std.env.var_os "CARGO" is Some named and (Path.new $ &named).is_file! = PathBuf.from named
  | _                                                                     =
    sibling = (rustc_path!).and_then (r -> r.parent!.map (d -> d.join "cargo"))
    | sibling is Some found and found.is_file! = found
    | _                                        = PathBuf.from "cargo"

cargo_verdict : &Ready -> &Path -> &[RustcMessage] -> &str -> bool -> Result CheckOutcome String
cargo_verdict ready root messages stderr succeeded =
  | messages.is_empty! and not succeeded =
    trimmed = stderr.trim_end!
    Err $ format "error: cargo check failed:\n{trimmed}"
  | _                                    =
    wanted      = (Path.new $ &ready.path).canonicalize!.ok!
    diagnostics = Vec.new!
    failed      = false
    it = messages.iter!
    loop
      Some message = it.next! else break
      generated = root.join (&message.path)
      | (std.fs.read_to_string $ map_beside $ &generated) is Ok text and (voltaic_diag.parse_map $ &text) is Ok map =
        | (root.join (&map.source_path)).canonicalize!.ok! != wanted            = ()
        | remap_file message (&map) (&ready.path) (&ready.source) is Some found =
          failed = failed or message.is_error!
          diagnostics.push (crate.mode_help.mode_help (&ready.program) (crate.typestate.state_help (&ready.program) found))
    Ok (CheckOutcome diagnostics: diagnostics failed: failed)
```

`CheckOutcome` is a verdict: its diagnostics and whether it failed. `ScratchDir` is a
directory removed when it is dropped.

```voltaic
@derive Debug Clone Default
pub data CheckOutcome
  pub diagnostics (Vec Diagnostic)
  pub failed      bool

pub(crate) data ScratchDir PathBuf

  pub(crate) path : &Path
  path = &it.0

  Drop
    drop : &mut Self -> ()
    drop it =
      _dropped = (std.fs.remove_dir_all $ &it.0).ok!

pub(crate) ScratchDir.new : &str -> Result Self String
ScratchDir.new tag =
  n     = NEXT.fetch_add 1 std.sync.atomic.Ordering.Relaxed
  pid   = std.process.id!
  dir   = std.env.temp_dir!.join (format "voltaic-{tag}-{pid}-{n}")
  shown = dir.display!.to_string!
  ((std.fs.create_dir_all $ &dir).map_err (e -> format "error: cannot create {shown}: {e}"))?
  Ok $ ScratchDir dir

test "creates and removes itself"
  gone =
    dir  = .expect "should create" $ ScratchDir.new "test"
    live = dir.path!.to_path_buf!
    assert $ live.is_dir!
    live
  assert (not gone.exists!) "the directory should be gone after the drop"

test "two directories do not collide"
  a = .expect "should create" $ ScratchDir.new "test"
  b = .expect "should create" $ ScratchDir.new "test"
  assert_ne a.path! b.path!

rust """
  pub(crate) static NEXT: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);
"""
```

`diagnose` turns a lexing or parsing failure into diagnostics, and `io_diagnostic` does
the same for a file that could not be read.

```voltaic
pub diagnose : &Path -> &str -> &ParseFailure -> Vec Diagnostic
diagnose path source failure =
  shown = path.display!.to_string!
  | failure is ParseFailure.Lex e          = vec (Diagnostic
    code: e.code.into!
    severity: voltaic_diag.Severity.Error
    message: e.message.clone!
    span: e.span
    related: Vec.new!
    notes: Vec.new!
    help: e.help.clone!
    path: shown
    source: source.to_string!)
  | failure is ParseFailure.Parse problems = (problems.iter!.map (e -> Diagnostic
    code: e.code.into!
    severity: voltaic_diag.Severity.Error
    message: e.message.clone!
    span: e.span
    related: Vec.new!
    notes: Vec.new!
    help: e.help.clone!
    path: shown.clone!
    source: source.to_string!)).collect!

test "carries a lex errors code and help across"
  source      = "main : ()\nmain =\n\tprint 1\n"
  failure     = .expect_err "a tab is an error" $ voltaic_parser.parse_source source
  diagnostics = diagnose (Path.new "a.vlt") source $ &failure
  assert_eq diagnostics.len! 1
  assert_eq diagnostics[0].code.text! "VLT0001"
  assert_eq diagnostics[0].path "a.vlt"
  assert diagnostics[0].help.is_some! "the lexer's help survives"

test "reports every recovered parse error"
  source      = "a : ()\na =\n  + 1\n\nb : ()\nb =\n  * \n"
  failure     = .expect_err "should fail" $ voltaic_parser.parse_source source
  diagnostics = diagnose (Path.new "a.vlt") source $ &failure
  count       = diagnostics.len!
  assert (count >= 2) "expected a diagnostic per error, got {count}"
  assert $ diagnostics.iter!.all (d -> d.source == source)

pub(crate) io_diagnostic : &str -> String -> Diagnostic
io_diagnostic path message = Diagnostic
  code: DiagnosticCode.Foreign $ "io".to_string!
  severity: voltaic_diag.Severity.Error
  message: message
  span: (0, 0)
  related: Vec.new!
  notes: Vec.new!
  help: None
  path: path.to_string!
  source: String.new!

test "renders without a snippet"
  d = io_diagnostic "a.vlt" $ "cannot read a.vlt: missing".to_string!
  assert_eq d.code.text! "io"
  assert_eq d.path "a.vlt"
  out = voltaic_diag.render (std.slice.from_ref $ &d) true
  assert (out.contains "cannot read") "{out}"
  assert (not out.contains "  |") "no snippet should be drawn:\n{out}"
```

`rustc_path` tries each `rustc` on `PATH`, then the path baked in at build time, then
`RUSTC`, and takes the first that `is_real_rustc` accepts, which runs `--version` and
reads the banner.

```voltaic
pub rustc_path : Option PathBuf
rustc_path =
  from_path = (std.env.var_os "PATH").into_iter!.flat_map (paths ->
    dirs : Vec PathBuf = ((std.env.split_paths $ &paths).map (dir -> dir.join "rustc")).collect!
    dirs)
  baked    = std.iter.once $ PathBuf.from $ env "VOLTAIC_RUSTC"
  from_env = ((std.env.var_os "RUSTC").map PathBuf.from).into_iter!

  ~((from_path.chain baked).chain from_env).find (candidate -> is_real_rustc candidate)

test "finds a rustc"
  found = .expect "the toolchain should provide a rustc" $ rustc_path!
  shown = found.display!
  assert (is_real_rustc $ &found) "{shown} is not rustc"

pub(crate) is_real_rustc : &Path -> bool
is_real_rustc candidate =
  | not candidate.is_file! = false
  | _                      =
    probed = ((Command.new candidate).arg "--version").output!
    probed.is_ok_and (o -> o.status.success! and (String.from_utf8_lossy $ &o.stdout).starts_with "rustc ")

test "rejects a program that is not rustc"
  assert $ not is_real_rustc (Path.new "/bin/sh")

test "rejects a path that does not exist"
  assert $ not is_real_rustc (Path.new "/nonexistent/rustc")

test "rejects a directory"
  assert $ not is_real_rustc (Path.new "/tmp")
```
