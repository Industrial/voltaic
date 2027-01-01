# The Cargo project around a session

A session run inside a Cargo project builds its expressions against the project: the
project's library, when it has one, and its dependencies. `Project` is what a session
needs to know about that project, read from `cargo metadata`.

```voltaic
import std.process.Command

import serde_json.Value

import crate.cargo_check_command.cargo_path
```

`Project` holds the project's root, its package name, whether it has a library target,
its `Cargo.lock` and its normal dependencies as manifest lines. `manifest` writes the
manifest of the session's own scratch package: a binary that depends on the project's
library by path and on each of its dependencies, in a workspace of its own with an
unoptimised profile.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data Project
  pub(crate) root         PathBuf
  pub(crate) name         String
  pub(crate) library      bool
  pub(crate) lock         (Option PathBuf)
  pub(crate) dependencies (Vec String)

  pub(crate) manifest : String
  manifest =
    out = String.from "[package]\nname = \"voltaic-session\"\nversion = \"0.0.0\"\nedition = \"2024\"\npublish = false\n\n[[bin]]\nname = \"session\"\npath = \"session.vrs\"\n\n[dependencies]\n"
    | library = out.push_str (&format "{(quoted (&name))} = {{ path = {(quoted (&root.display!.to_string!))} }}\n")
    each = dependencies.iter!
    loop
      Some line = each.next! else break
      out.push_str line
      out.push '\n'
    out.push_str "\n[workspace]\n\n[profile.dev]\nopt-level = 0\ndebug = 0\nstrip = \"debuginfo\"\nincremental = true\n"
    out
```

`find_root` is the nearest directory at or above a path that holds a `Cargo.toml`.

```voltaic
pub(crate) find_root : &Path -> Option PathBuf
find_root start = 'done
  at = Some start
  loop
    Some dir = at else break
    | (dir.join "Cargo.toml").is_file! =
      break 'done Some $ dir.to_path_buf!
    at = dir.parent!
  None
```

`Project::read` runs `cargo metadata --offline --no-deps` on the manifest, finds the
package the manifest declares, and reads its name, whether it has a library, its
dependencies and the workspace's lock file.

```voltaic
pub(crate) Project.read : &Path -> Result Project String
Project.read root =
  cargo       = (cargo_path!).ok_or_else (-> "error: no cargo found. A session inside a Cargo project is built by cargo, so it needs the Rust toolchain on PATH.".to_string!)
  manifest    = root.join "Cargo.toml"
  shown       = manifest.display!.to_string!
  mut command = Command.new $ &cargo
  command.args (["metadata", "--format-version", "1", "--no-deps", "--offline", "--manifest-path"])
  command.arg (&manifest)
  out = command.output!.map_err (e -> format "error: cannot run cargo metadata: {e}")
  | not out.status.success! =
    reason = String.from_utf8_lossy $ &out.stderr
    Err $ format "error: cargo metadata failed for {shown}:\n{(.trim_end reason)}"
  | _                       =
    document : Value = (serde_json.from_slice $ &out.stdout).map_err (e -> format "error: cargo metadata printed something that is not JSON: {e}")
    canonical        = manifest.canonicalize!.map_err (e -> format "error: cannot resolve {shown}: {e}")
    | (document.get "packages").and_then (p -> p.as_array!) is Some packages =
      | packages.iter!.find (p -> is_manifest p $ &canonical) is Some package =
        | text_at package "name" is Some name =
          library = ((package.get "targets").and_then (t -> t.as_array!)).is_some_and (targets -> targets.iter!.any is_library)
          dependencies : Vec String = ((package.get "dependencies").and_then (d -> d.as_array!)).map_or Vec.new! (all -> (all.iter!.filter_map dependency_line).collect!)
          lock = ((text_at document "workspace_root").map (w -> (PathBuf.from w).join "Cargo.lock")).filter (l -> l.is_file!)
          Ok (Project
            root: canonical.parent!.map_or root.to_path_buf! Path.to_path_buf
            name: name
            library: library
            lock: lock
            dependencies: dependencies)
        | _                                   = Err $ "error: cargo metadata named no package".to_string!
      | _                                                                     = Err $ format "error: {shown} declares no package, only a workspace; start the session inside one of its members"
    | _                                                                      = Err $ format "error: cargo metadata listed no packages for {shown}"

is_manifest : &Value -> &Path -> bool
is_manifest package canonical =
  | text_at package "manifest_path" is Some written = (Path.new $ &written).canonicalize!.is_ok_and (p -> p == canonical)
  | _                                               = false

is_library : &Value -> bool
is_library target = ((target.get "kind").and_then (k -> k.as_array!)).is_some_and (kinds -> kinds.iter!.any (k -> k.as_str! == Some "lib" or k.as_str! == Some "rlib"))

text_at : &Value -> &str -> Option String
text_at value key = ((value.get key).and_then (x -> x.as_str!)).map String.from

quoted : &str -> String
quoted text = (serde_json.to_string text).unwrap_or_default!
```

`dependency_line` writes a normal dependency as a manifest line, keeping a rename,
where it comes from (a path, a git source with its pinned revision, or a version
requirement), and its features. Dev and build dependencies are left out.

```voltaic
pub(crate) dependency_line : &Value -> Option String
dependency_line dependency =
  | not (dependency.get "kind").is_some_and (k -> k.is_null!) = None
  | _                                                         =
    name       = text_at dependency "name"
    key        = (text_at dependency "rename").unwrap_or_else (-> name.clone!)
    mut fields = Vec.new!
    | key != name = fields.push (format "package = {(quoted (&name))}")
    located = ~located_at dependency
    | located is Some field = fields.push field
    defaults = (dependency.get "uses_default_features").and_then (d -> d.as_bool!)
    | defaults == Some false = fields.push "default-features = false".to_string!
    features : Vec String = ((dependency.get "features").and_then (f -> f.as_array!)).map_or Vec.new! (all -> (all.iter!.filter_map (f -> f.as_str!.map quoted)).collect!)
    | not features.is_empty! = fields.push (format "features = [{(.join ", " (.as_slice features))}]")
    Some $ format "{(quoted (&key))} = {{ {(.join ", " (.as_slice fields))} }}"

located_at : &Value -> Option String
located_at dependency =
  | text_at dependency "path" is Some path                                   = Some $ format "path = {(quoted (&path))}"
  | text_at dependency "source" is Some source and source.starts_with "git+" =
    rest = (source.trim_start_matches "git+").to_string!
    url  = (rest.split (['?', '#'])).next!.unwrap_or ""
    | rest.split_once '#' is Some pinned = Some $ format "git = {(quoted url)}, rev = {(quoted pinned.1)}"
    | _                                  = Some $ format "git = {(quoted url)}"
  | _                                                                        = (text_at dependency "req").map (req -> format "version = {(quoted (&req))}")
```

`choose` picks the project for a session: none when `--no-project` is given, the
directory `--project` names, or the project around the current directory. A project
that cannot be read is reported and the session runs outside it.

```voltaic
pub(crate) choose : Option PathBuf -> bool -> Result (Option Project) String
choose named standalone =
  | standalone         = Ok None
  | &named is Some dir =
    found = Project.read dir
    found.map Some
  | _                  =
    | std.env.current_dir! is Ok here =
      | (find_root $ &here) is Some root =
        | Project.read (&root) is Ok found    =
          | not found.library = eprintln "note: `{found.name}` has no library target, so the session sees its dependencies but not its own items"
          Ok $ Some found
        | Project.read (&root) is Err message =
          eprintln "{message}\nnote: the session runs outside the project"
          Ok None
      | _                                = Ok None
    | _                               = Ok None

test "a renamed path dependency keeps its package, path and features"
  dependency : Value = .expect "should parse" $ serde_json.from_str "{{\"name\": \"units\", \"rename\": \"u\", \"kind\": null, \"path\": \"/p/units\", \"req\": \"*\", \"features\": [\"fast\"], \"uses_default_features\": false}}"
  assert_eq (dependency_line $ &dependency) (Some $ "\"u\" = {{ package = \"units\", path = \"/p/units\", default-features = false, features = [\"fast\"] }}".to_string!)

test "a registry dependency keeps its version"
  dependency : Value = .expect "should parse" $ serde_json.from_str "{{\"name\": \"serde\", \"kind\": null, \"req\": \"^1.0\"}}"
  assert_eq (dependency_line $ &dependency) (Some $ "\"serde\" = {{ version = \"^1.0\" }}".to_string!)

test "a dev or build dependency is not copied"
  dependency : Value = .expect "should parse" $ serde_json.from_str "{{\"name\": \"x\", \"kind\": \"dev\", \"req\": \"1\"}}"
  assert_eq (dependency_line $ &dependency) None
```
