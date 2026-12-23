# `voltaic explain`

`voltaic explain` prints what the compiler knows about a function: its program
skeleton, the outline of its signature, effects and calls that
[`skeleton`](skeleton.vlt.md) builds. It also writes the `.skel.json` beside generated
Rust. The skeleton is [doc 120](<../../../docs/120 - 122 - Program Skeleton.md>).

```voltaic
@!voltaic::propagate

import serde_json::{Map, Value}

import crate::run::usage
import crate::skeleton::{VERSION, function_names, outline, skeleton_of}
```

`ExplainArgs` is the parsed command line: a function's name, the files or directories to
search, `--json` and `--all`. `parse_explain_args` reads it; `--all`, or a single
argument that names a source file, lists every function instead of one. With no path
the current directory is searched.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data ExplainArgs
  pub(crate) name   String
  pub(crate) inputs (Vec PathBuf)
  pub(crate) json   bool
  pub(crate) all    bool

pub(crate) parse_explain_args : &[String] -> Result ExplainArgs String
parse_explain_args args =
  mut name : Option String = None
  mut inputs = Vec::new ()
  mut json = false
  mut all = false
  mut it = args.iter ()
  loop
    Some arg = it.next () else break
    | arg == "--json"                                =
      json := true
    | arg == "--all"                                 =
      all := true
    | all && name.is_none () && !arg.starts_with '-' =
      name := Some $ String::new ()
      inputs.push (PathBuf::from arg)
    | arg.starts_with '-'                            =
      help = usage ()
      return Err $ format! \-> "error: unknown flag `{arg}`\n\n{help}"
    | name.is_none ()                                =
      name := Some $ arg.clone ()
    | _                                              = inputs.push (PathBuf::from arg)
  | all && name.is_none ()                                                                                       = name := Some $ String::new ()
  | !all && inputs.is_empty () && name.as_ref ().is_some_and (\n -> n.ends_with ".vlt" || n.ends_with ".vlt.md") =
    inputs.push (PathBuf::from $ name.clone ().unwrap_or_default ())
    name := Some $ String::new ()
    all := true
  Some named = name else
    help = usage ()
    return Err $ format! \-> "error: explain needs the name of a function\n\n{help}"
  | inputs.is_empty () = inputs.push (PathBuf::from ".")
  Ok (ExplainArgs {
    name = named,
    inputs,
    json,
    all,
  })
```

`explain_command` gathers the sources under the inputs, builds each one's skeleton, and
keeps the functions whose name, or whose template's name for a specialised copy,
matches. It prints each function's outline with its file, or the matches as one JSON
document, followed by notes on what the compiler could not read in the files that
matched. `unread_notes` asks the driver for those, and `named` is the match.

```voltaic
pub(crate) explain_command : &[String] -> Result () String
explain_command args =
  parsed    = parse_explain_args args
  mut files = Vec::new ()
  mut it = parsed.inputs.iter ()
  loop
    Some input = it.next () else break
    | input.is_dir () =
      mut it1 = (voltaic_driver::vlt_tree input).into_iter ()
      loop
        Some rel = it1.next () else break
        files.push (input.join rel)
    | _               = files.push (input.clone ())
  mut found = Vec::new ()
  mut notes : Vec String = Vec::new ()
  mut it = files.iter ()
  loop
    Some file = it.next () else break
    explicit = parsed.inputs.contains file
    Some skeleton = (skeleton_file file explicit)? else continue
    Some functions = (skeleton.get "functions").and_then Value::as_array else continue
    before = found.len ()
    mut it1 = functions.iter ()
    loop
      Some function = it1.next () else break
      | parsed.all || named function (&parsed.name) = found.push (function.clone ())
    | found.len () > before = notes.extend $ unread_notes file
  | found.is_empty () =
    return Err $ format! \-> "error: no function called `{parsed.name}` in {(files.len ())} file(s)"
  | parsed.json       =
    mut document = Map::new ()
    _            = document.insert ("skeleton".to_string ()) (Value::from VERSION)
    _            = document.insert ("functions".to_string ()) (Value::Array found)
    text         = (serde_json::to_string_pretty $ &Value::Object document).map_err (\e -> format! \-> "error: cannot write the JSON: {e}")
    println! \-> "{text}"
    return Ok ()
  mut it = found.iter ()
  loop
    Some function = it.next () else break
    file = ((function.get "file").and_then Value::as_str).unwrap_or ""
    print! \-> "{file}: {(outline function)}"
  mut it = notes.iter ()
  loop
    Some note = it.next () else break
    println! \-> "note: {note}"
  Ok ()

unread_notes : &PathBuf -> Vec String
unread_notes file =
  Ok raw = std::fs::read_to_string file else return Vec::new ()
  source = voltaic_driver::voltaic_text file raw
  Ok program = voltaic_parser::parse_source $ &source else return Vec::new ()
  voltaic_driver::unread_listing (&program) (file.as_path ()) (&source)

named : &Value -> &str -> bool
named function name =
  | (function.get "name").and_then Value::as_str == Some name =
    return true
  Some origin = function.get "origin" else return false
  (origin.get "template").and_then Value::as_str == Some name
```

`skeleton_file` parses and analyses one file and returns its skeleton; a file that does
not parse is skipped unless it was named on the command line.

```voltaic
pub(crate) skeleton_file : &PathBuf -> bool -> Result (Option Value) String
skeleton_file file explicit =
  shown  = file.display ().to_string ()
  raw    = (std::fs::read_to_string file).map_err (\e -> format! \-> "error: cannot read {shown}: {e}")
  source = voltaic_driver::voltaic_text file raw
  parsed = ~voltaic_parser::parse_source $ &source
  | parsed.is_err () && !explicit =
    return Ok None
  mut program = parsed.map_err (\e -> format! \-> "error: {shown} does not parse: {e | ?}")
  written     = function_names $ &program
  _           = voltaic_driver::analyse_with (&mut program) file false
  Ok $ Some $ skeleton_of (&program) (&source) file shown (written.as_slice ())
```

`skeleton_path`, `write_skeleton` and `skeleton_text` write the `.skel.json` beside a
`.vrs`. `Skeletons` is the driver's `Artifact` for it, so the directory build writes a
skeleton for every file it builds.

```voltaic
pub(crate) skeleton_path : &Path -> PathBuf
skeleton_path output = output.with_extension "skel.json"

pub(crate) write_skeleton : &Path -> &voltaic_ast::Program -> &str -> &Path -> &[String] -> Result () String
write_skeleton output program source input written =
  target = skeleton_path output
  shown  = target.display ().to_string ()
  ended  = skeleton_text program source input (&input.display ().to_string ()) written
  ((std::fs::write (&target) (&ended)).map_err (\e -> format! \-> "error: cannot write {shown}: {e}"))?
  Ok ()

pub(crate) skeleton_text : &voltaic_ast::Program -> &str -> &Path -> &str -> &[String] -> String
skeleton_text program source at shown written =
  skeleton = skeleton_of program source at (shown.to_string ()) written
  (serde_json::to_string_pretty $ &skeleton).map_or_else (\_ -> String::new ()) (\text -> format! \-> "{text}\n")

pub(crate) data Skeletons = Skeletons

instance voltaic_driver::Artifact Skeletons
  names : &Self -> &voltaic_ast::Program -> Vec String
  names it program = function_names program

  artifact : &Self -> &voltaic_ast::Program -> &str -> &Path -> &str -> &[String] -> String
  artifact it program source at shown written = skeleton_text program source at shown written

test "explain takes the function's name, then paths"
  args   = vec! \-> "main".to_string () \-> "a.vlt".to_string ()
  parsed = (parse_explain_args $ args.as_slice ()).expect "should parse"
  assert_eq! \-> parsed.name \-> "main".to_string ()
  assert_eq! \-> parsed.inputs \-> vec! \-> PathBuf::from "a.vlt"
  assert! \-> !parsed.json

test "explain with no path searches the current directory"
  args   = vec! \-> "--json".to_string () \-> "main".to_string ()
  parsed = (parse_explain_args $ args.as_slice ()).expect "should parse"
  assert! \-> parsed.json
  assert_eq! \-> parsed.inputs \-> vec! \-> PathBuf::from "."

test "explain without a name is refused"
  parsed = parse_explain_args $ &Vec::new ()
  assert! \-> parsed.unwrap_err ().contains "needs the name"

test "the skeleton sits beside the generated Rust"
  assert_eq! \-> skeleton_path $ Path::new "a/b/main.vrs" \-> PathBuf::from "a/b/main.skel.json"
```
