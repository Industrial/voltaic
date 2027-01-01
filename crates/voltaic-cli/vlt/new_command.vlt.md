# `voltaic new`

`new_command` writes a new Cargo project into an empty directory, named after the
directory. The project is five files embedded from `crates/voltaic-cli/template/`, with
the project's name, the compiler's version and the program's file name filled in. The
program is a literate `src/app.vlt.md` unless `--plain` asks for a `src/app.vlt`, and
`--json` reports what was created as a JSON document.

```voltaic
import serde_json.Value

import crate.run.usage

pub(crate) new_command : &[String] -> Result () String
new_command raw =
  json = raw.iter!.any (a -> a == "--json")
  plain = raw.iter!.any (a -> a == "--plain")
  args : Vec String = (raw.iter!.filter (a -> a.as_str! != "--json" and a.as_str! != "--plain")).cloned!.collect!
  | args.first! is Some target =
    | args.len! > 1 =
      help = usage!
      Err $ format "error: new takes one directory\n\n{help}"
    | _             =
      root  = Path.new target
      shown = root.display!.to_string!
      | occupied root = Err $ format "error: {shown} exists and is not empty; new writes only into an empty directory"
      | _             =
        | root.file_name!.and_then (s -> s.to_str!) is Some name =
          | not valid_name name = Err $ format "error: `{name}` is not a package name: use ASCII letters, digits, `-` and `_`, starting with a letter"
          | _                   =
            version = env "CARGO_PKG_VERSION"
            program = (template plain)[3].0
            refused : Option String = None
            it = (template plain).into_iter!
            loop
              Some file = it.next! else break
              (relative, text) = file
              path             = root.join relative
              written          = path.display!.to_string!
              | path.parent! is Some parent and (std.fs.create_dir_all parent).is_err! =
                refused = Some $ format "error: cannot create the directory of {written}"
                break
              | _                                                                      =
                filled = ((text.replace "{{{{name}}}}" name).replace "{{{{voltaic_version}}}}" version).replace "{{{{program}}}}" program
                | std.fs.write (&path) filled is Err e =
                  refused = Some $ format "error: cannot write {written}: {e}"
                  break
            | refused is Some message = Err message
            | json                    =
              files : Vec Value = ((template plain).iter!.map (f -> Value.String $ f.0.to_string!)).collect!
              crate.diagnostics_json.show $ &crate.diagnostics_json.answer Vec.new! (vec ("created", Value.String $ shown.clone!) ("files", Value.Array files))
              Ok ()
            | _                       =
              print "created {shown}; run it with: cd {shown} && cargo run"
              Ok ()
        | _                                                      = Err $ format "error: cannot name a project after {shown}"
  | _                          =
    help = usage!
    Err $ format "error: new needs a directory\n\n{help}"
```

`template` is the five files, `occupied` is true for a file or a directory with
anything in it, and `valid_name` accepts the package names Cargo accepts.

```voltaic
pub(crate) template : bool -> [(&'static str, &'static str); 5]
template plain =
  program : (&'static str, &'static str) =
    | plain = ("src/app.vlt", include_str "../template/src/app.vlt")
    | _     = ("src/app.vlt.md", include_str "../template/src/app.vlt.md")
  [("Cargo.toml", include_str "../template/Cargo.toml.in"), ("build.rs", include_str "../template/build.rs"), ("src/main.rs", include_str "../template/src/main.rs"), program, (".gitignore", include_str "../template/gitignore")]

pub(crate) occupied : &Path -> bool
occupied root =
  | root.is_file!                      = true
  | std.fs.read_dir root is Ok entries = entries.count! > 0
  | _                                  = false

pub(crate) valid_name : &str -> bool
valid_name name =
  mut chars = name.chars!
  | chars.next! is Some first and first.is_ascii_alphabetic! = chars.all (c -> c.is_ascii_alphanumeric! or c == '-' or c == '_')
  | _                                                        = false

test "refuses a name cargo would refuse"
  assert $ not valid_name "1st"
  assert $ not valid_name "has space"
  assert $ not valid_name ""
  assert $ valid_name "my-service_2"

test "every template file is embedded"
  it = (template false).into_iter!.chain (template true)
  loop
    Some file = it.next! else break
    (relative, text) = file
    assert (not text.is_empty!) "{relative} is empty"

test "the program is literate unless plain is asked for"
  assert_eq (template false)[3].0 "src/app.vlt.md"
  assert_eq (template true)[3].0 "src/app.vlt"
```
