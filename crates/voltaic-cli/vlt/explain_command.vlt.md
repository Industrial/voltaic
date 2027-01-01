# `voltaic explain`

`voltaic explain` prints what the compiler knows about a function: its program
skeleton, the outline of its signature, effects and calls that
[`skeleton`](skeleton.vlt.md) builds. It also writes the `.skel.json` beside generated
Rust. The skeleton is [doc 120](<../../../docs/120 - 122 - Program Skeleton.md>).

```voltaic
import serde_json.{Map, Value}

import crate.run.usage
import crate.skeleton.{VERSION, function_names, outline, skeleton_of}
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
  mut parsed           = ExplainArgs name: String.new! inputs: Vec.new! json: false all: false
  name : Option String = (args.iter!.try_fold None (held arg -> explain_arg arg held $ &mut parsed))?
  | parsed.all and name.is_none!                                                                                               =
    name = Some $ String.new!
  | not parsed.all and parsed.inputs.is_empty! and name.as_ref!.is_some_and (n -> n.ends_with ".vlt" or n.ends_with ".vlt.md") =
    parsed.inputs.push (PathBuf.from $ name.clone!.unwrap_or_default!)
    name = Some $ String.new!
    parsed.all = true

  | name is Some named =
    | parsed.inputs.is_empty! = parsed.inputs.push (PathBuf.from ".")
    Ok (ExplainArgs name: named ...parsed)
  | _                  =
    help = usage!
    Err $ format "error: explain needs the name of a function\n\n{help}"

explain_arg : &String -> Option String -> &mut ExplainArgs -> Result (Option String) String
explain_arg arg name parsed =
  | arg == "--json"                                          =
    parsed.json = true
    Ok name
  | arg == "--all"                                           =
    parsed.all = true
    Ok name
  | parsed.all and name.is_none! and not arg.starts_with '-' =
    parsed.inputs.push (PathBuf.from arg)
    Ok $ Some String.new!
  | arg.starts_with '-'                                      =
    help = usage!
    Err $ format "error: unknown flag `{arg}`\n\n{help}"
  | name.is_none!                                            = Ok $ Some arg.clone!
  | _                                                        =
    parsed.inputs.push (PathBuf.from arg)
    Ok name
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
  mut files = Vec.new!
  it = parsed.inputs.iter!
  loop
    Some input = it.next! else break
    | input.is_dir! =
      it1 = (voltaic_driver.vlt_tree input).into_iter!
      loop
        Some rel = it1.next! else break
        files.push (input.join rel)
    | _             = files.push input.clone!
  mut found          = Vec.new!
  notes : Vec String = Vec.new!
  it = files.iter!
  loop
    Some file = it.next! else break
    explicit = parsed.inputs.contains file
    | (skeleton_file file explicit)? is Some skeleton and (skeleton.get "functions").and_then Value.as_array is Some functions =
      before = found.len!
      it1 = functions.iter!
      loop
        Some function = it1.next! else break
        | parsed.all or named function (&parsed.name) = found.push function.clone!
      | found.len! > before = notes.extend $ unread_notes file
  | found.is_empty! = Err $ format "error: no function called `{parsed.name}` in {(files.len!)} file(s)"
  | parsed.json     =
    mut document = Map.new!
    _            = document.insert "skeleton".to_string! (Value.from VERSION)
    _            = document.insert "functions".to_string! (Value.Array found)
    text         = (serde_json.to_string_pretty $ &Value.Object document).map_err (e -> format "error: cannot write the JSON: {e}")
    print "{text}"
    Ok ()
  | _               =
    each = found.iter!
    loop
      Some function = each.next! else break
      file = ((function.get "file").and_then Value.as_str).unwrap_or ""
      std.print "{file}: {(outline function)}"
    each = notes.iter!
    loop
      Some note = each.next! else break
      print "note: {note}"
    Ok ()

unread_notes : &PathBuf -> Vec String
unread_notes file =
  | std.fs.read_to_string file is Ok raw =
    source = voltaic_driver.voltaic_text file raw
    | (voltaic_parser.parse_source $ &source) is Ok program = voltaic_driver.unread_listing (&program) file.as_path! (&source)
    | _                                                     = Vec.new!
  | _                                    = Vec.new!

named : &Value -> &str -> bool
named function name =
  | (function.get "name").and_then Value.as_str == Some name = true
  | _                                                        =
    | function.get "origin" is Some origin = (origin.get "template").and_then Value.as_str == Some name
    | _                                    = false
```

`skeleton_file` parses and analyses one file and returns its skeleton; a file that does
not parse is skipped unless it was named on the command line.

```voltaic
pub(crate) skeleton_file : &PathBuf -> bool -> Result (Option Value) String
skeleton_file file explicit =
  shown  = file.display!.to_string!
  raw    = (std.fs.read_to_string file).map_err (e -> format "error: cannot read {shown}: {e}")
  source = voltaic_driver.voltaic_text file raw
  parsed = ~voltaic_parser.parse_source $ &source
  | parsed.is_err! and not explicit = Ok None
  | _                               =
    program = parsed.map_err (e -> format "error: {shown} does not parse: {e | ?}")
    written = function_names $ &program
    _       = voltaic_driver.analyse_with (&mut program) file false
    Ok $ Some $ skeleton_of (&program) (&source) file shown written.as_slice!
```

`skeleton_path`, `write_skeleton` and `skeleton_text` write the `.skel.json` beside a
`.vrs`. `Skeletons` is the driver's `Artifact` for it, so the directory build writes a
skeleton for every file it builds.

```voltaic
pub(crate) skeleton_path : &Path -> PathBuf
skeleton_path output = output.with_extension "skel.json"

pub(crate) write_skeleton : &Path -> &voltaic_ast.Program -> &str -> &Path -> &[String] -> Result () String
write_skeleton output program source input written =
  target = skeleton_path output
  shown  = target.display!.to_string!
  ended  = skeleton_text program source input (&input.display!.to_string!) written
  ((std.fs.write (&target) (&ended)).map_err (e -> format "error: cannot write {shown}: {e}"))?
  Ok ()

pub(crate) skeleton_text : &voltaic_ast.Program -> &str -> &Path -> &str -> &[String] -> String
skeleton_text program source at shown written =
  skeleton = skeleton_of program source at shown.to_string! written
  (serde_json.to_string_pretty $ &skeleton).map_or_else (_ -> String.new!) (text -> format "{text}\n")

pub(crate) data Skeletons = Skeletons

  voltaic_driver.Artifact
    names : &Self -> &voltaic_ast.Program -> Vec String
    names it program = function_names program

    artifact : &Self -> &voltaic_ast.Program -> &str -> &Path -> &str -> &[String] -> String
    artifact it program source at shown written = skeleton_text program source at shown written

test "explain takes the function's name, then paths"
  args   = vec "main".to_string! "a.vlt".to_string!
  parsed = (parse_explain_args $ args.as_slice!).expect "should parse"
  assert_eq parsed.name "main".to_string!
  assert_eq parsed.inputs (vec $ PathBuf.from "a.vlt")
  assert $ not parsed.json

test "explain with no path searches the current directory"
  args   = vec "--json".to_string! "main".to_string!
  parsed = (parse_explain_args $ args.as_slice!).expect "should parse"
  assert parsed.json
  assert_eq parsed.inputs (vec $ PathBuf.from ".")

test "explain without a name is refused"
  parsed = parse_explain_args $ &Vec.new!
  assert $ parsed.unwrap_err!.contains "needs the name"

test "the skeleton sits beside the generated Rust"
  assert_eq (skeleton_path $ Path.new "a/b/main.vrs") (PathBuf.from "a/b/main.skel.json")
```
