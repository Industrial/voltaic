# `voltaic check`

Checking a file is two verdicts. The first is Voltaic's own and is immediate: parse,
analyse, lint. The second is rustc's, on the Rust the file emits, with every message
mapped back to the `.vlt`. The two are separate steps so an editor can show the first
while the second runs. [doc 12, Rustc Remapping](<../../../docs/12 - 07 - Rustc Remapping.md>) describes the remapping and [doc 99, Diagnostics Without Signatures](<../../../docs/99 - 101 - Diagnostics Without Signatures.md>) the diagnostics
Lattice adds.

`check` runs both and waits.

```voltaic
@!voltaic::propagate

import std::process::Command

import crate::compile_tree::map_beside
import crate::remap
import crate::remap::remap_file

pub check : &Path -> &str -> Result CheckOutcome String
check path source =
  pass = provisional path source
  | pass.is_final () =
    return Ok (CheckOutcome {
      diagnostics = pass.diagnostics,
      failed = pass.failed,
    })
  mut diagnostics = pass.diagnostics.clone ()
  mut running     = (RustcPass::start pass)?
  verdict         = running.wait ()?
  diagnostics.extend verdict.diagnostics
  Ok (CheckOutcome {
    diagnostics,
    failed = verdict.failed,
  })
```

`provisional` is the first verdict. A parse failure or any refusal from
[`annotate`](annotate.vlt.md) is final, and there is nothing to give rustc. Otherwise it
returns the lint warnings and a `Ready` holding the emitted Rust and its source map.

```voltaic
pub provisional : &Path -> &str -> Provisional
provisional path source =
  vlt_path = path.display ().to_string ()
  mut program =
    | voltaic_parser::parse_source source is Ok parsed   = parsed
    | voltaic_parser::parse_source source is Err failure =
      return Provisional {
        diagnostics = diagnose path source $ &failure,
        failed = true,
        ready = None,
      }

  analysis = crate::annotate::analyse_at (&mut program) path
  | !analysis.open.is_empty () =
    return Provisional {
      diagnostics = crate::annotate::refusals path source (analysis.open.as_slice ()),
      failed = true,
      ready = None,
    }

  diagnostics = crate::lint path source (Some $ &program)
  scope   = voltaic_emit::MethodScope::enter $ voltaic_emit::MethodTable::from_spans $ analysis.methods.as_slice ()
  emitted = voltaic_emit::emit_with_map (&program) source (&vlt_path)
  drop scope
  Provisional {
    diagnostics,
    failed = false,
    ready = Some (Ready {
      program,
      r#rust = emitted.0,
      map = emitted.1,
      path = vlt_path,
      source = source.to_string (),
    }),
  }
```

A diagnostic from Lattice's own judgement is provisional: `standing` keeps it only when
rustc also failed, and `confirmed` adds rustc's diagnostics to what stands.

```voltaic
pub is_provisional : &Diagnostic -> bool
is_provisional diagnostic = diagnostic.code == DiagnosticCode::from voltaic_diag::Code::LatticeConflict

pub confirmed : &[Diagnostic] -> &CheckOutcome -> Vec Diagnostic
confirmed lattice verdict =
  mut found = standing lattice verdict
  found.extend (verdict.diagnostics.iter ().cloned ())
  found

pub standing : &[Diagnostic] -> &CheckOutcome -> Vec Diagnostic
standing lattice verdict = (lattice.iter ().filter (\d -> verdict.failed || !is_provisional d)).cloned ().collect ()
```

`Provisional` is the first verdict, `Ready` what a second verdict needs.

```voltaic
pub data Provisional
  pub diagnostics (Vec Diagnostic)
  pub failed      bool
  ready           (Option Ready)

  pub is_final : bool
  is_final = ready.is_none ()

data Ready
  program voltaic_ast::Program
  r#rust  String
  map     voltaic_diag::SourceMap
  path    String
  source  String
```

A `RustcPass` is a running compiler. `start` writes the Rust to a scratch directory and
spawns `rustc`, or `cargo check` when the file belongs to a Cargo project that builds
its Voltaic in a build script. `poll` asks without blocking, `wait` blocks, and `cancel`
kills the child. `verdict` parses the JSON messages from the child's stderr and remaps
them through [`remap`](remap.vlt.md).

```voltaic
pub data RustcPass
  child   std::process::Child
  dir     ScratchDir
  vrs     String
  ready   Ready
  project (Option PathBuf)

  pub is_cargo : bool
  is_cargo = project.is_some ()

  pub label : &'static str
  label =
    | project.is_some () = "cargo check"
    | _                       = "rustc"

  pub poll : &mut Self -> Option (Result CheckOutcome String)
  poll =
    waited = child.try_wait ()
    | waited is Ok None          = None
    | waited is Ok (Some status) = Some $ it.verdict (status.success ())
    | waited is Err e            = Some $ Err $ format! \-> "error: cannot wait for rustc: {e}"

  pub wait : &mut Self -> Result CheckOutcome String
  wait =
    status = child.wait ().map_err (\e -> format! \-> "error: cannot wait for rustc: {e}")
    ~it.verdict (status.success ())

  pub cancel : &mut Self -> ()
  cancel =
    _killed = child.kill ().ok ()
    _waited = child.wait ().ok ()
    ()

  verdict : &Self -> bool -> Result CheckOutcome String
  verdict succeeded =
    stderr = (std::fs::read_to_string $ dir.path ().join "stderr").unwrap_or_default ()
    messages : Vec RustcMessage = (stderr.lines ().filter_map RustcMessage::parse).collect ()
    | project.as_deref () is Some root =
      return ~cargo_verdict (&ready) root (messages.as_slice ()) (&stderr) succeeded
    | messages.is_empty () && !succeeded    =
      trimmed = stderr.trim_end ()
      return Err $ format! \-> "error: rustc failed:\n{trimmed}"
    failed = messages.iter ().any RustcMessage::is_error
    diagnostics : Vec Diagnostic = (messages.iter ().map (\m -> crate::mode_help::mode_help (&ready.program) (crate::typestate::state_help (&ready.program) (remap m (&ready.map) (&ready.path) (&ready.source) (&vrs) (&ready.r#rust))))).collect ()
    Ok (CheckOutcome {
      diagnostics,
      failed,
    })

pub RustcPass::start : Provisional -> Result Self String
RustcPass::start pass =
  Some ready = pass.ready else return Err $ "error: nothing to check: the file did not reach the emitter".to_string ()
  ~RustcPass::start_rustc ready

pub RustcPass::start_warm : Provisional -> Result RustcPass String
RustcPass::start_warm pass =
  Some ready = pass.ready else return Err $ "error: nothing to check: the file did not reach the emitter".to_string ()
  | cargo_project (Path::new $ &ready.path) is Some root =
    return ~RustcPass::start_cargo ready root
  ~RustcPass::start_rustc ready

RustcPass::start_rustc : Ready -> Result RustcPass String
RustcPass::start_rustc ready =
  rustc = (rustc_path ()).ok_or_else (\-> "error: no rustc found. `voltaic check` compiles the generated Rust, so it needs the Rust toolchain on PATH.".to_string ())

  dir = (ScratchDir::new "check")?
  vrs      = dir.path ().join "check.vrs"
  vrs_path = vrs.display ().to_string ()
  ((std::fs::write (&vrs) (&ready.r#rust)).map_err (\e -> format! \-> "error: cannot write {vrs_path}: {e}"))?
  err_file = (std::fs::File::create $ dir.path ().join "stderr").map_err (\e -> format! \-> "error: cannot capture rustc's output: {e}")

  rustc_shown = rustc.display ().to_string ()
  mut command = Command::new $ &rustc
  command.args (["--edition", "2024", "--error-format=short", "--emit=metadata"])
  command.arg "-o"
  command.arg (dir.path ().join "check.rmeta")
  command.arg (&vrs)
  command.stdin (std::process::Stdio::null ())
  command.stdout (std::process::Stdio::null ())
  command.stderr (std::process::Stdio::from err_file)
  child = command.spawn ().map_err (\e -> format! \-> "error: cannot run {rustc_shown}: {e}")
  Ok (RustcPass {
    child,
    dir,
    vrs = vrs_path,
    ready,
    project = None,
  })

pub const CARGO_CHECK_VARIABLE : &str = "VOLTAIC_CHECK_CARGO"
```

`cargo_project` finds the nearest `Cargo.toml` above a source and accepts it when its
`build.rs` calls `voltaic_driver::compile_dir`. Setting `VOLTAIC_CHECK_CARGO=0` turns
the lookup off. `cargo_verdict` keeps the messages that belong to the file checked.

```voltaic
pub cargo_project : &Path -> Option PathBuf
cargo_project source =
  | std::env::var_os CARGO_CHECK_VARIABLE is Some off && off == "0" =
    return None
  start = source.canonicalize ().ok ()
  mut it = start.ancestors ().skip 1
  loop
    Some dir = it.next () else break
    | !(dir.join "Cargo.toml").is_file () =
      continue
    script = (std::fs::read_to_string $ dir.join "build.rs").unwrap_or_default ()
    | script.contains "voltaic_driver::compile_dir" =
      return Some $ dir.to_path_buf ()
    return None
  None

RustcPass::start_cargo : Ready -> PathBuf -> Result RustcPass String
RustcPass::start_cargo ready root =
  cargo       = cargo_path ()
  dir         = (ScratchDir::new "cargo-check")?
  err_file    = (std::fs::File::create $ dir.path ().join "stderr").map_err (\e -> format! \-> "error: cannot capture cargo's output: {e}")
  cargo_shown = cargo.display ().to_string ()
  mut command = Command::new $ &cargo
  command.args (["check", "--message-format=short", "--color=never", "--quiet"])
  command.current_dir (&root)
  command.stdin (std::process::Stdio::null ())
  command.stdout (std::process::Stdio::null ())
  command.stderr (std::process::Stdio::from err_file)
  child = command.spawn ().map_err (\e -> format! \-> "error: cannot run {cargo_shown}: {e}")
  Ok (RustcPass {
    child,
    dir,
    vrs = String::new (),
    ready,
    project = Some root,
  })

cargo_path : PathBuf
cargo_path =
  | std::env::var_os "CARGO" is Some named && (Path::new $ &named).is_file () =
    return PathBuf::from named
  sibling = (rustc_path ()).and_then (\r -> r.parent ().map (\d -> d.join "cargo"))
  | sibling is Some found && found.is_file () =
    return found
  PathBuf::from "cargo"

cargo_verdict : &Ready -> &Path -> &[RustcMessage] -> &str -> bool -> Result CheckOutcome String
cargo_verdict ready root messages stderr succeeded =
  | messages.is_empty () && !succeeded =
    trimmed = stderr.trim_end ()
    return Err $ format! \-> "error: cargo check failed:\n{trimmed}"
  wanted          = (Path::new $ &ready.path).canonicalize ().ok ()
  mut diagnostics = Vec::new ()
  mut failed      = false
  mut it = messages.iter ()
  loop
    Some message = it.next () else break
    generated = root.join (&message.path)
    Ok text = std::fs::read_to_string $ map_beside $ &generated else continue
    Ok map = voltaic_diag::parse_map $ &text else continue
    | (root.join (&map.source_path)).canonicalize ().ok () != wanted =
      continue
    Some found = remap_file message (&map) (&ready.path) (&ready.source) else continue
    failed := failed || message.is_error ()
    diagnostics.push (crate::mode_help::mode_help (&ready.program) (crate::typestate::state_help (&ready.program) found))
  Ok (CheckOutcome {
    diagnostics,
    failed,
  })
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

pub(crate) ScratchDir::new : &str -> Result Self String
ScratchDir::new tag =
  n     = NEXT.fetch_add 1 std::sync::atomic::Ordering::Relaxed
  pid   = std::process::id ()
  dir   = (std::env::temp_dir ()).join (format! \-> "voltaic-{tag}-{pid}-{n}")
  shown = dir.display ().to_string ()
  ((std::fs::create_dir_all $ &dir).map_err (\e -> format! \-> "error: cannot create {shown}: {e}"))?
  Ok $ ScratchDir dir

instance Drop ScratchDir
  drop : &mut Self -> ()
  drop it =
    _dropped = (std::fs::remove_dir_all $ &it.0).ok ()
    ()

test "creates and removes itself"
  gone =
    dir  = .expect "should create" $ ScratchDir::new "test"
    live = dir.path ().to_path_buf ()
    assert! \-> live.is_dir ()
    live
  assert! \-> !gone.exists () \-> "the directory should be gone after the drop"

test "two directories do not collide"
  a = .expect "should create" $ ScratchDir::new "test"
  b = .expect "should create" $ ScratchDir::new "test"
  assert_ne! \-> a.path () \-> b.path ()

pub(crate) static NEXT : std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new 0
```

`diagnose` turns a lexing or parsing failure into diagnostics, and `io_diagnostic` does
the same for a file that could not be read.

```voltaic
pub diagnose : &Path -> &str -> &ParseFailure -> Vec Diagnostic
diagnose path source failure =
  shown = path.display ().to_string ()
  | failure is ParseFailure::Lex e          = vec! \-> Diagnostic {
    code = e.code.into (),
    severity = voltaic_diag::Severity::Error,
    message = e.message.clone (),
    span = e.span,
    related = Vec::new (),
    notes = Vec::new (),
    help = e.help.clone (),
    path = shown,
    source = source.to_string (),
  }
  | failure is ParseFailure::Parse problems = (problems.iter ().map (\e -> Diagnostic {
    code = e.code.into (),
    severity = voltaic_diag::Severity::Error,
    message = e.message.clone (),
    span = e.span,
    related = Vec::new (),
    notes = Vec::new (),
    help = e.help.clone (),
    path = shown.clone (),
    source = source.to_string (),
  })).collect ()

test "carries a lex errors code and help across"
  source      = "main : ()\nmain =\n\tprint 1\n"
  failure     = .expect_err "a tab is an error" $ voltaic_parser::parse_source source
  diagnostics = diagnose (Path::new "a.vlt") source $ &failure
  assert_eq! \-> diagnostics.len () \-> 1
  assert_eq! \-> diagnostics[0].code.text () \-> "VLT0001"
  assert_eq! \-> diagnostics[0].path \-> "a.vlt"
  assert! \-> diagnostics[0].help.is_some () \-> "the lexer's help survives"

test "reports every recovered parse error"
  source      = "a : ()\na =\n  + 1\n\nb : ()\nb =\n  * \n"
  failure     = .expect_err "should fail" $ voltaic_parser::parse_source source
  diagnostics = diagnose (Path::new "a.vlt") source $ &failure
  count       = diagnostics.len ()
  assert! \-> count >= 2 \-> "expected a diagnostic per error, got {count}"
  assert! \-> diagnostics.iter ().all (\d -> d.source == source)

pub(crate) io_diagnostic : &str -> String -> Diagnostic
io_diagnostic path message = Diagnostic {
  code = DiagnosticCode::Foreign $ "io".to_string (),
  severity = voltaic_diag::Severity::Error,
  message,
  span = (0, 0),
  related = Vec::new (),
  notes = Vec::new (),
  help = None,
  path = path.to_string (),
  source = String::new (),
}

test "renders without a snippet"
  d = io_diagnostic "a.vlt" $ "cannot read a.vlt: missing".to_string ()
  assert_eq! \-> d.code.text () \-> "io"
  assert_eq! \-> d.path \-> "a.vlt"
  out = voltaic_diag::render (std::slice::from_ref $ &d) true
  assert! \-> out.contains "cannot read" \-> "{out}"
  assert! \-> !out.contains "  |" \-> "no snippet should be drawn:\n{out}"
```

`rustc_path` tries each `rustc` on `PATH`, then the path baked in at build time, then
`RUSTC`, and takes the first that `is_real_rustc` accepts, which runs `--version` and
reads the banner.

```voltaic
pub rustc_path : Option PathBuf
rustc_path =
  from_path = (std::env::var_os "PATH").into_iter ().flat_map (\paths ->
    dirs : Vec PathBuf = ((std::env::split_paths $ &paths).map (\dir -> dir.join "rustc")).collect ()
    dirs)
  baked    = std::iter::once $ PathBuf::from $ env! \-> "VOLTAIC_RUSTC"
  from_env = ((std::env::var_os "RUSTC").map PathBuf::from).into_iter ()

  ~((from_path.chain baked).chain from_env).find (\candidate -> is_real_rustc candidate)

test "finds a rustc"
  found = .expect "the toolchain should provide a rustc" $ rustc_path ()
  shown = found.display ()
  assert! \-> is_real_rustc $ &found \-> "{shown} is not rustc"

pub(crate) is_real_rustc : &Path -> bool
is_real_rustc candidate =
  | !candidate.is_file () =
    return false
  probed = ((Command::new candidate).arg "--version").output ()
  probed.is_ok_and (\o -> o.status.success () && (String::from_utf8_lossy $ &o.stdout).starts_with "rustc ")

test "rejects a program that is not rustc"
  assert! \-> !is_real_rustc (Path::new "/bin/sh")

test "rejects a path that does not exist"
  assert! \-> !is_real_rustc (Path::new "/nonexistent/rustc")

test "rejects a directory"
  assert! \-> !is_real_rustc (Path::new "/tmp")
```
