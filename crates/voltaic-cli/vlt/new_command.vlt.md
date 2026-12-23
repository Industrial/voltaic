# `voltaic new`

`new_command` writes a new Cargo project into an empty directory, named after the
directory. The project is five files embedded from `crates/voltaic-cli/template/`, with
the project's name, the compiler's version and the program's file name filled in. The
program is a literate `src/app.vlt.md` unless `--plain` asks for a `src/app.vlt`, and
`--json` reports what was created as a JSON document.

```voltaic
import serde_json::Value

import crate::run::usage

pub(crate) new_command : &[String] -> Result () String
new_command raw =
  json = raw.iter ().any (\a -> a == "--json")
  plain = raw.iter ().any (\a -> a == "--plain")
  args : Vec String = (raw.iter ().filter (\a -> a.as_str () != "--json" && a.as_str () != "--plain")).cloned ().collect ()
  Some target = args.first () else
    help = usage ()
    return Err $ format! \-> "error: new needs a directory\n\n{help}"
  | args.len () > 1 =
    help = usage ()
    return Err $ format! \-> "error: new takes one directory\n\n{help}"
  root  = Path::new target
  shown = root.display ().to_string ()
  | occupied root =
    return Err $ format! \-> "error: {shown} exists and is not empty; new writes only into an empty directory"
  Some name = root.file_name ().and_then (\s -> s.to_str ()) else return Err $ format! \-> "error: cannot name a project after {shown}"
  | !valid_name name =
    return Err $ format! \-> "error: `{name}` is not a package name: use ASCII letters, digits, `-` and `_`, starting with a letter"
  version = env! \-> "CARGO_PKG_VERSION"
  program = (template plain)[3].0
  mut it = (template plain).into_iter ()
  loop
    Some file = it.next () else break
    (relative, text) = file
    path             = root.join relative
    written          = path.display ().to_string ()
    | path.parent () is Some parent && (std::fs::create_dir_all parent).is_err () =
      return Err $ format! \-> "error: cannot create the directory of {written}"
    filled = ((text.replace "{{{{name}}}}" name).replace "{{{{voltaic_version}}}}" version).replace "{{{{program}}}}" program
    | std::fs::write (&path) filled is Err e =
      return Err $ format! \-> "error: cannot write {written}: {e}"
  | json =
    files : Vec Value = ((template plain).iter ().map (\f -> Value::String $ f.0.to_string ())).collect ()
    crate::diagnostics_json::show $ &crate::diagnostics_json::answer (Vec::new ()) (vec! \-> ("created", Value::String $ shown.clone ()) \-> ("files", Value::Array files))
    return Ok ()
  println! \-> "created {shown}; run it with: cd {shown} && cargo run"
  Ok ()
```

`template` is the five files, `occupied` is true for a file or a directory with
anything in it, and `valid_name` accepts the package names Cargo accepts.

```voltaic
pub(crate) template : bool -> [(&'static str, &'static str); 5]
template plain =
  program : (&'static str, &'static str) =
    | plain = ("src/app.vlt", include_str! \-> "../template/src/app.vlt")
    | _     = ("src/app.vlt.md", include_str! \-> "../template/src/app.vlt.md")
  [("Cargo.toml", include_str! \-> "../template/Cargo.toml.in"), ("build.rs", include_str! \-> "../template/build.rs"), ("src/main.rs", include_str! \-> "../template/src/main.rs"), program, (".gitignore", include_str! \-> "../template/gitignore")]

pub(crate) occupied : &Path -> bool
occupied root =
  | root.is_file ()                      =
    return true
  | std::fs::read_dir root is Ok entries =
    return entries.count () > 0
  false

pub(crate) valid_name : &str -> bool
valid_name name =
  mut chars = name.chars ()
  | chars.next () is Some first && first.is_ascii_alphabetic () =
    return chars.all (\c -> c.is_ascii_alphanumeric () || c == '-' || c == '_')
  false

test "refuses a name cargo would refuse"
  assert! \-> !valid_name "1st"
  assert! \-> !valid_name "has space"
  assert! \-> !valid_name ""
  assert! \-> valid_name "my-service_2"

test "every template file is embedded"
  mut it = (template false).into_iter ().chain (template true)
  loop
    Some file = it.next () else break
    (relative, text) = file
    assert! \-> !text.is_empty () \-> "{relative} is empty"

test "the program is literate unless plain is asked for"
  assert_eq! \-> (template false)[3].0 \-> "src/app.vlt.md"
  assert_eq! \-> (template true)[3].0 \-> "src/app.vlt"
```
