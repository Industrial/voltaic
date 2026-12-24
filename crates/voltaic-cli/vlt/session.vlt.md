# Evaluation sessions

A `Session` answers an expression by compiling it. It keeps the definitions loaded or
entered so far and the values bound at the prompt, writes them with the expression into
one program whose `main` binds the expression's value and reports its type and `Debug`
text, transpiles that program, builds it with rustc (or with cargo, inside a project),
and runs it. `voltaic eval` and `voltaic repl` are its two callers. The design is
[doc 86 §8.10](<../../../docs/86 - Voltaic 2.md#810-an-expression-is-answered-by-compiling-it>).

```voltaic
@!voltaic::propagate

import std::process::{Command, Output}

import voltaic_ast::{Block, ClauseBody, Expr, FnDecl, Item, Pattern, Program}
import voltaic_driver::{RustcMessage, diagnose, remap, rustc_path}

import crate::cargo_check_command::cargo_path
import crate::project::Project
```

`VALUE` is the name the expression's binding is written with, and `HIDDEN` the generated
name it is renamed to before emitting, so user code cannot collide with it. `REPORT` is
the call that writes the value's report, and `SHOWN` the name diagnostics give the
session's source. `scaffold` is the Rust appended to every program, which defines the
report functions.

```voltaic
pub(crate) const VALUE : &str = "voltaic_value"
pub(crate) const HIDDEN : &str = "__vlt_value"
pub(crate) const REPORT : &str = "__vlt_report(__vlt_type_name(&__vlt_value), (&&__VltShow(&__vlt_value)).__vlt_debug())"
pub(crate) const SHOWN : &str = "<session>"

pub(crate) scaffold : &'static str
scaffold = include_str! \-> "../scaffold/eval.rs"
```

An `Answer` is the value's type, its `Debug` text when it has one, and the effect row of
`main`. `judgement` prints `name : type`, with ` ! row` when the row is not empty.
`Answer::read` reads the report file: the type, then the word `debug` and the value, or
something else when the type has no `Debug`.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data Answer
  pub(crate) ty    String
  pub(crate) debug (Option String)
  pub(crate) row   String

  pub(crate) judgement : &str -> String
  judgement name =
    | row.is_empty () = format! \-> "{name} : {ty}"
    | _                    = format! \-> "{name} : {ty} ! {row}"

pub(crate) Answer::read : &str -> String -> Option Answer
Answer::read text row =
  mut lines = text.splitn 3 '\n'
  head      = lines.next ()?
  ty        = head.to_string ()
  flag      = lines.next ()?
  rest      = lines.next ().unwrap_or ""
  debug =
    | flag == "debug" = Some $ rest.to_string ()
    | _               = None
  Some (Answer {
    ty,
    debug,
    row,
  })

test "reads a value that has Debug"
  answer = .expect "should read" $ Answer::read "i32\ndebug\n42" (String::new ())
  assert_eq! \-> answer.ty \-> "i32"
  assert_eq! \-> answer.debug \-> Some $ "42".to_string ()
  assert_eq! \-> answer.judgement "-" \-> "- : i32"

test "reads a value that has no Debug"
  answer = .expect "should read" $ Answer::read "Opaque\nopaque\n" ("io".to_string ())
  assert_eq! \-> answer.debug \-> None
  assert_eq! \-> answer.judgement "x" \-> "x : Opaque ! io"

test "keeps a value that spans lines"
  answer = .expect "should read" $ Answer::read "String\ndebug\n\"a\nb\"" (String::new ())
  assert_eq! \-> answer.debug \-> Some $ "\"a\nb\"".to_string ()

test "a report with no flag is not an answer"
  assert_eq! \-> Answer::read "i32" (String::new ()) \-> None
```

`Session` holds the definitions and values, its directory, whether it owns that
directory, the project it builds against, and the diagnostics of the last failure.

- `source` writes the program: each definition, then a `main` that binds every value,
  binds the expression to `VALUE`, and reports it, followed by the scaffold in a `rust`
  block.
- `compile` parses and analyses that program, refusing what the analysis left open,
  hides the value's binder, emits, writes the source and the Rust into the directory and
  builds them. A rustc error on the generated Rust is remapped to the session's source.
- `run_compiler` builds with rustc, unoptimised and incremental in the session
  directory, or with cargo when there is a project.
- `evaluate` compiles and runs the program and reads its report.
- `define` adds a definition, keeping it only when the session still compiles, and
  answers the judgements of the names it defines. `bind` adds a value the same way.

```voltaic
pub(crate) data Session
  pub(crate) definitions (Vec String)
  pub(crate) values      (Vec String)
  pub(crate) dir         PathBuf
  pub(crate) owned       bool
  pub(crate) project     (Option Project)
  pub(crate) found       (std::cell::RefCell (Vec voltaic_diag::Diagnostic))

  pub(crate) told : Vec voltaic_diag::Diagnostic -> String
  told diagnostics =
    rendered = voltaic_diag::render (&diagnostics) true
    _earlier = found.replace diagnostics
    rendered

  pub(crate) source : &str -> String
  source expression =
    mut out = String::new ()
    mut each = definitions.iter ()
    loop
      Some definition = each.next () else break
      out.push_str (definition.trim_end ())
      out.push_str "\n\n"
    out.push_str "main : ()\nmain =\n"
    mut each = values.iter ()
    loop
      Some value = each.next () else break
      indented value "  " $ &mut out
    out.push_str "  "
    out.push_str VALUE
    trimmed = expression.trim ()
    | trimmed.contains '\n' =
      out.push_str " =\n"
      indented trimmed "    " $ &mut out
    | _                     =
      out.push_str " = "
      out.push_str trimmed
      out.push '\n'
    out.push_str "  rust\n    "
    out.push_str REPORT
    out.push_str "\n  ()\n\nrust\n"
    indented (scaffold ()) "  " $ &mut out
    out

  pub(crate) compile : &str -> Result (PathBuf, String) String
  compile expression =
    text        = it.source expression
    path        = dir.join "session.vlt"
    mut program = (voltaic_parser::parse_source $ &text).map_err (\failure -> it.told (diagnose (Path::new SHOWN) (&text) (&failure)))
    analysis    = voltaic_driver::analyse_at (&mut program) (&path)
    | !analysis.open.is_empty () =
      return Err $ it.told (voltaic_driver::refusals (Path::new SHOWN) (&text) (analysis.open.as_slice ()))
    row = main_row $ &program
    hide_value $ &mut program
    scope   = voltaic_emit::MethodScope::enter $ voltaic_emit::MethodTable::from_spans $ analysis.methods.as_slice ()
    emitted = voltaic_emit::emit_with_map (&program) (&text) SHOWN
    drop scope
    vrs       = dir.join "session.vrs"
    vrs_shown = vrs.display ().to_string ()
    ((std::fs::write (&path) (&text)).map_err (\e -> format! \-> "error: cannot write the session: {e}"))?
    ((std::fs::write (&vrs) (&emitted.0)).map_err (\e -> format! \-> "error: cannot write {vrs_shown}: {e}"))?
    built  = it.run_compiler (&vrs)
    binary = built.0
    out    = built.1
    | out.status.success () =
      return Ok (binary, row)
    stderr = String::from_utf8_lossy $ &out.stderr
    messages : Vec RustcMessage = ((stderr.lines ().filter_map RustcMessage::parse).filter (\m -> m.path.ends_with "session.vrs")).collect ()
    | messages.is_empty () =
      trimmed = stderr.trim_end ()
      return Err $ format! \-> "error: the session did not build:\n{trimmed}"
    diagnostics : Vec voltaic_diag::Diagnostic = ((messages.iter ().filter (\m -> m.is_error ())).map (\m -> remap m (&emitted.1) SHOWN (&text) (&vrs_shown) (&emitted.0))).collect ()
    Err $ it.told diagnostics

  pub(crate) run_compiler : &Path -> Result (PathBuf, Output) String
  run_compiler vrs =
    | &project is Some found_local =
      return cargo_build (&dir) found_local
    rustc       = (rustc_path ()).ok_or_else (\-> "error: no rustc found. `voltaic eval` compiles every input, so it needs the Rust toolchain on PATH.".to_string ())
    binary      = dir.join "session"
    incremental = format! \-> "incremental={(.display (dir.join "incremental"))}"
    mut command = Command::new $ &rustc
    command.args (["--edition", "2024", "--error-format=short", "--crate-name", "session", "-C", "opt-level=0", "-C", "debuginfo=0", "-C", "strip=debuginfo", "-A", "warnings", "-C"])
    command.arg incremental
    command.arg "-o"
    command.arg (&binary)
    command.arg vrs
    out = command.output ().map_err (\e -> format! \-> "error: cannot run rustc: {e}")
    Ok (binary, out)

  pub(crate) evaluate : &str -> Result Answer String
  evaluate expression =
    built  = it.compile expression
    report = dir.join "report"
    _gone  = (std::fs::remove_file $ &report).ok ()
    status = ((Command::new $ &built.0).env "VOLTAIC_EVAL_REPORT" (&report)).status ()
    ran    = status.map_err (\e -> format! \-> "error: cannot run the compiled input: {e}")
    | !ran.success () =
      return Err $ format! \-> "error: the input did not finish: {ran}"
    text = (std::fs::read_to_string $ &report).map_err (\e -> format! \-> "error: the input finished without reporting its value: {e}")
    (Answer::read (&text) built.1).ok_or_else (\-> "error: the input's report is malformed".to_string ())

  pub(crate) define : &mut Self -> &str -> Result (Vec String) String
  define definition =
    definitions.push (definition.to_string ())
    | it.compile "()" is Err message =
      _dropped = definitions.pop ()
      return Err message
    Ok $ judgements (&it.source "()") $ definition

  pub(crate) bind : &mut Self -> &str -> &str -> Result Answer String
  bind name value =
    values.push (value.to_string ())
    | it.evaluate name is Ok answer   = Ok answer
    | it.evaluate name is Err message =
      _dropped = values.pop ()
      Err message
```

`cargo_build` writes the project's session manifest and its lock file into the
directory and runs `cargo build` there.

```voltaic
cargo_build : &Path -> &Project -> Result (PathBuf, Output) String
cargo_build dir project =
  manifest = dir.join "Cargo.toml"
  wanted   = project.manifest ()
  | (std::fs::read_to_string $ &manifest).ok () != Some (wanted.clone ()) = ((std::fs::write (&manifest) (&wanted)).map_err (\e -> format! \-> "error: cannot write the session's manifest: {e}"))?
  copied = dir.join "Cargo.lock"
  | &project.lock is Some lock && !copied.exists () =
    _copied = (std::fs::copy lock (&copied)).ok ()
  cargo       = (cargo_path ()).ok_or_else (\-> "error: no cargo found. A session inside a Cargo project is built by cargo, so it needs the Rust toolchain on PATH.".to_string ())
  mut command = Command::new $ &cargo
  command.args (["build", "--quiet", "--message-format", "short", "--manifest-path"])
  command.arg (&manifest)
  command.env "CARGO_TARGET_DIR" (dir.join "target")
  command.current_dir dir
  out = command.output ().map_err (\e -> format! \-> "error: cannot run cargo: {e}")
  Ok ((dir.join "target").join "debug/session", out)
```

`Session::open` uses the directory `--session` names, which is kept, or a fresh one under
the temporary directory, which is removed when the session is dropped.

```voltaic
pub(crate) Session::open : Option PathBuf -> Option Project -> Result Self String
Session::open kept project =
  dir =
    | &kept is Some chosen = chosen.clone ()
    | _                    =
      n   = NEXT.fetch_add 1 std::sync::atomic::Ordering::Relaxed
      pid = std::process::id ()
      (std::env::temp_dir ()).join (format! \-> "voltaic-session-{pid}-{n}")
  shown = dir.display ().to_string ()
  ((std::fs::create_dir_all $ &dir).map_err (\e -> format! \-> "error: cannot create the session directory {shown}: {e}"))?
  Ok (Session {
    definitions = Vec::new (),
    values = Vec::new (),
    dir,
    owned = kept.is_none (),
    project,
    found = std::cell::RefCell::new $ Vec::new (),
  })

instance Drop Session
  drop : &mut Self -> ()
  drop it =
    | it.owned =
      _dropped = (std::fs::remove_dir_all $ &it.dir).ok ()
    ()

pub(crate) static NEXT : std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new 0
```

`indented` copies text under a prefix. `main_row` is the effect row Lattice infers for
`main`. `hide_value` and the three functions under it rename the value's binder in
`main` to `HIDDEN`.

```voltaic
indented : &str -> &str -> &mut String -> ()
indented text prefix out =
  mut lines = text.lines ()
  loop
    Some line = lines.next () else break
    | !line.is_empty () = out.push_str prefix
    out.push_str line
    out.push '\n'
  ()

main_row : &Program -> String
main_row program =
  mut settled = program.clone ()
  voltaic_driver::settle_members $ &mut settled
  found = voltaic_lattice::walk $ &settled
  | found.find "main" is Some main && !main.row.is_empty () = main.row.to_string ()
  | _                                                       = String::new ()

hide_value : &mut Program -> ()
hide_value program =
  mut it = program.items.iter_mut ()
  loop
    Some item = it.next () else break
    | item is Item::Fn decl && decl.name.text == "main" = hide_in decl
  ()

hide_in : &mut FnDecl -> ()
hide_in decl =
  mut clauses = decl.clauses.iter_mut ()
  loop
    Some clause = clauses.next () else break
    | &mut clause.body is ClauseBody::Plain block = hide_in_block block
  ()

hide_in_block : &mut Block -> ()
hide_in_block block =
  mut stmts = block.stmts.iter_mut ()
  loop
    Some stmt = stmts.next () else break
    | &mut stmt.expr is Expr::Binding binding = hide_binder $ &mut binding.pattern
  ()

hide_binder : &mut Pattern -> ()
hide_binder pattern =
  | pattern is Pattern::Binding ident && ident.text == VALUE = ident.text := HIDDEN.to_string ()
  ()

test "the value's binder takes the generated name"
  mut session = .expect "should open" $ Session::open None None
  session.values.push ("x = 1".to_string ())
  text        = session.source "x + 1"
  mut program = .expect "the session parses" $ voltaic_parser::parse_source $ &text
  hide_value $ &mut program
  emitted = voltaic_emit::emit_with_map (&program) (&text) SHOWN
  assert! \-> emitted.0.contains "let __vlt_value = x + 1;" \-> "{emitted.0}"
  assert! \-> !emitted.0.contains VALUE \-> "{emitted.0}"
```

`judgements` infers the program and prints the judgement, row and modes of each function
a definition declares, and `defined_names` lists those functions.

```voltaic
judgements : &str -> &str -> Vec String
judgements text written =
  Ok parsed = voltaic_parser::parse_source text else return Vec::new ()
  Ok defined = voltaic_parser::parse_source written else return Vec::new ()
  mut program = parsed
  voltaic_driver::settle_members $ &mut program
  found   = voltaic_lattice::walk $ &program
  outcome = voltaic_lattice::solve_with (&found.store) (&found.known)
  names   = defined_names $ &defined
  mut out = Vec::new ()
  mut it = found.definitions.iter ()
  loop
    Some definition = it.next () else break
    | !names.contains (&definition.name) =
      continue
    resolved = voltaic_lattice::annotated (&definition.judged (&outcome)) (&definition.row) (&definition.name)
    shown_row =
      | definition.row.is_empty () = String::new ()
      | _                          = format! \-> " ! {definition.row}"
    shown_modes =
      | definition.modes.is_empty () = String::new ()
      | _                            =
        every = (definition.shown_modes ().iter ().map (\m -> format! \-> "{(voltaic_lattice::shown_binder (&m.0))} {m.1}")).collect () : Vec String
        format! \-> " @ {(.join ", " (.as_slice every))}"
    out.push (format! \-> "{definition.name} : {resolved}{shown_row}{shown_modes}")
  out

defined_names : &Program -> Vec String
defined_names program =
  mut names = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Fn decl = names.push (decl.name.text.clone ())
  names
```

`Options` are the session's flags, shared by `eval` and `repl`: `--load`, `--session`,
`--project` and `--no-project`. `take` reads one at a position and says how many
arguments it used, and `open` chooses the project, opens the session and loads the
files.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data Options
  pub(crate) loads      (Vec PathBuf)
  pub(crate) session    (Option PathBuf)
  pub(crate) project    (Option PathBuf)
  pub(crate) standalone bool

  pub(crate) take : &mut Self -> &[String] -> usize -> Result usize String
  take args i =
    flag = args[i].as_str ()
    | flag == "--no-project"                                         =
      standalone := true
      return Ok 1
    | flag != "--load" && flag != "--session" && flag != "--project" =
      return Ok 0
    Some value = args.get (i + 1) else return Err $ format! \-> "error: `{flag}` needs a path"
    path = PathBuf::from value
    | flag == "--load"    = loads.push path
    | flag == "--session" = session := Some path
    | _                   = project := Some path
    Ok 2

  pub(crate) open : &Self -> Result Session String
  open =
    chosen     = (crate::project::choose (it.project.clone ()) standalone)?
    mut opened = (Session::open (session.clone ()) chosen)?
    mut each = loads.iter ()
    loop
      Some load = each.next () else break
      shown = load.display ().to_string ()
      text  = (std::fs::read_to_string load).map_err (\e -> format! \-> "error: cannot read {shown}: {e}")
      opened.definitions.push text
    Ok opened

pub(crate) Options::new : Self
Options::new = Options {
  loads = Vec::new (),
  session = None,
  project = None,
  standalone = false,
}

test "takes the session flags and leaves the rest"
  args        = ["--load".to_string (), "a.vlt".to_string (), "--no-project".to_string (), "1".to_string ()]
  mut options = Options::new ()
  assert_eq! \-> options.take (&args) 0 \-> Ok 2
  assert_eq! \-> options.take (&args) 2 \-> Ok 1
  assert_eq! \-> options.take (&args) 3 \-> Ok 0
  assert_eq! \-> options.loads \-> vec! \-> PathBuf::from "a.vlt"
  assert! \-> options.standalone

test "a path flag needs its path"
  args        = ["--project".to_string ()]
  mut options = Options::new ()
  taken       = options.take (&args) 0
  assert! \-> taken.is_err ()
```
