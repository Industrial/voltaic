# Where a dependency's interface files are

A file that imports another crate reads that crate's interface files, and never its
sources. Inside a workspace laid out like this one they sit at
`<root>/crates/<name>/vlt/`. Any other dependency, a crate from a registry, a git
checkout or a path dependency outside that layout, ships them beside its sources in
`<package>/vlt/`, since every published crate's `include` lists `vlt/**/*.sig`.
[Doc 143 §1.5](<../../../docs/143 - The Workspace and the Freeze.md#15-how-a-published-crate-carries-it>)
is the rule: ask the workspace layout first, then the package directory cargo resolved
for the crate.

`crate_vlt_dir` gives the `vlt/` directory a named crate's interface files are read from,
and `crate_interfaces` the files in it. A crate is named as an import spells it, with `-`
and `_` alike.

```voltaic
import std.path.Path
import std.process.Command

pub PACKAGES_FORMAT : &str = "voltaic packages 1"

pub crate_vlt_dir : &Path -> &str -> Option PathBuf
crate_vlt_dir from named = 'done
  | crate.resolve.workspace_above from is Some root =
    dir = ((root.join "crates").join named).join "vlt"
    | dir.is_dir! =
      break 'done Some dir
  wanted = named.replace "-" "_"
  it = (package_dirs from).into_iter!
  loop
    Some row = it.next! else break
    | row.0.replace "-" "_" == wanted =
      break 'done Some $ row.2.join "vlt"
  None

pub crate_interfaces : &Path -> &str -> Vec PathBuf
crate_interfaces from named =
  found = Vec.new!
  | crate_vlt_dir from named is Some dir = crate.resolve.gather (&dir) $ &mut found
  found.sort!
  found
```

`package_dirs` lists, for the `Cargo.lock` above a source, every locked package whose
directory holds a `vlt/`, as name, version and directory. It asks `cargo metadata` once
per lock file and caches the answer under `target/voltaic/`, named for the hash of the
lock file's bytes, so an edit to `Cargo.lock` asks again and nothing else does. Inside a
build script, where `OUT_DIR` is set, it never runs cargo, since cargo is already
running: it reads the cache `voltaic sig --import` or an earlier analysis left, or finds
nothing. A package named twice at different versions is left out, as
[`dependency`](dependency.vlt.md) leaves out a sidecar it cannot choose. When cargo
answers nothing, because it is missing, fails, or cannot be started at all (the seed runs
under WASI, which has no processes), nothing is cached, so a later run with cargo asks
again.

```voltaic
pub package_dirs : &Path -> Vec (String, String, PathBuf)
package_dirs from =
  | crate.dependency.lock_root from is Some root =
    | std.fs.read (root.join "Cargo.lock") is Ok lock =
      cache = packages_cache (&root) $ &lock
      | (std.fs.read_to_string $ &cache) is Ok text and text.starts_with PACKAGES_FORMAT = read_packages $ &text
      | (std.env.var_os "OUT_DIR").is_some!                                              = Vec.new!
      | _                                                                                = ~refresh_packages (&root) $ &cache
    | _                                               = Vec.new!
  | _                                            = Vec.new!

pub refresh_packages : &Path -> &Path -> Vec (String, String, PathBuf)
refresh_packages root cache =
  printed = cargo_metadata root
  | printed.is_empty! = Vec.new!
  | _                 =
    listed = unique $ located $ manifests_of $ printed
    text   = render_packages $ listed.as_slice!
    | cache.parent! is Some dir and (std.fs.create_dir_all dir).is_ok! =
      scratch = cache.with_extension (format "{(std.process.id!)}.tmp")
      | (std.fs.write (&scratch) text).is_ok! =
        _renamed = (std.fs.rename (&scratch) cache).ok!
        ()
    listed

pub packages_cache : &Path -> &[u8] -> PathBuf
packages_cache root lock =
  hash = blake3.hash lock
  ((crate.dependency.target_dir root).join "voltaic").join (format "packages-{hash}.txt")
```

`cargo_metadata` runs `cargo metadata` offline and returns what it printed, or nothing
when cargo is missing or fails. `manifests_of` reads every `manifest_path` out of that
JSON, which is the only field needed: a package's directory is its manifest's, and its
name and version are read from the manifest itself, for the few packages that hold a
`vlt/`.

```voltaic
cargo_metadata : &Path -> String
cargo_metadata root =
  cargo =
    | std.env.var_os "CARGO" is Some chosen = PathBuf.from chosen
    | _                                     = PathBuf.from "cargo"
  mut command = Command.new (&cargo)
  command.args (["metadata", "--format-version", "1", "--offline", "--color", "never"])
  command.current_dir root
  command.stdin std.process.Stdio.null!
  command.stderr std.process.Stdio.null!
  | command.output! is Ok out =
    | not out.status.success! = String.new!
    | _                       = (String.from_utf8_lossy (&out.stdout)).to_string!
  | _                         = String.new!

pub(crate) manifests_of : &str -> Vec PathBuf
manifests_of json =
  found : Vec PathBuf = Vec.new!
  needle = "\"manifest_path\":\""
  rest = json
  loop
    Some at = rest.find needle else break
    after = &rest[at + needle.len!..rest.len!]
    value = json_string after
    found.push (PathBuf.from value.0)
    rest = &after[value.1..after.len!]
  found

json_string : &str -> (String, usize)
json_string text = 'done
  out     = String.new!
  escaped = false
  it = text.char_indices!
  loop
    Some pair = it.next! else break
    c = pair.1
    | escaped   =
      escaped = false
      | c == 'n' = out.push '\n'
      | c == 't' = out.push '\t'
      | _        = out.push c
    | c == '\\' =
      escaped = true
    | c == '"'  =
      break 'done (out, pair.0 + 1)
    | _         = out.push c
  (out, text.len!)
```

`located` keeps the manifests whose directory holds a `vlt/` and reads each one's name and
version, `unique` drops a name that appears twice, and `render_packages` and
`read_packages` write and read the cache: a header line, then one tab-separated row per
package.

```voltaic
pub(crate) located : Vec PathBuf -> Vec (String, String, PathBuf)
located manifests =
  found : Vec (String, String, PathBuf) = Vec.new!
  it = manifests.into_iter!
  loop
    Some manifest = it.next! else break
    | manifest.parent! is Some dir =
      | not (dir.join "vlt").is_dir!                 = ()
      | std.fs.read_to_string (&manifest) is Ok text =
        named = package_field (&text) "name"
        | named.is_empty! = ()
        | _               =
          found.push (named, package_field (&text) "version", dir.to_path_buf!)
          ()
  found

unique : Vec (String, String, PathBuf) -> Vec (String, String, PathBuf)
unique rows =
  kept : Vec (String, String, PathBuf) = Vec.new!
  it = rows.iter!
  loop
    Some row = it.next! else break
    same = (rows.iter!.filter (r -> r.0 == row.0 and r.2 != row.2)).count!
    | same == 0 and not kept.iter!.any (k -> k.2 == row.2) = kept.push row.clone!
  kept.sort!
  kept

pub(crate) package_field : &str -> &str -> String
package_field manifest key = 'done
  inside = false
  it = manifest.lines!
  loop
    Some raw = it.next! else break
    line = raw.trim!
    | line.starts_with '['                                                =
      inside = line == "[package]"
    | inside and line.split_once '=' is Some pair and pair.0.trim! == key =
      break 'done (pair.1.trim!.trim_matches '"').to_string!
  String.new!

render_packages : &[(String, String, PathBuf)] -> String
render_packages rows =
  out = format "{PACKAGES_FORMAT}\n"
  it = rows.iter!
  loop
    Some row = it.next! else break
    out.push_str (&format "{row.0}\t{row.1}\t{(row.2.display!)}\n")
  out

read_packages : &str -> Vec (String, String, PathBuf)
read_packages text =
  found : Vec (String, String, PathBuf) = Vec.new!
  it = text.lines!.skip 1
  loop
    Some line = it.next! else break
    fields : Vec (&str) = (line.splitn 3 '\t').collect!
    | fields.len! == 3 = found.push (fields[0].to_string!, fields[1].to_string!, PathBuf.from fields[2])
  found

test "every manifest path is read out of cargo's JSON, escapes and all"
  json = "{{\"packages\":[{{\"name\":\"up\",\"manifest_path\":\"/a/up/Cargo.toml\"}},{{\"manifest_path\":\"/b/q\\\"x/Cargo.toml\",\"name\":\"q\"}}]}}"
  assert_eq (manifests_of json) (vec (PathBuf.from "/a/up/Cargo.toml") (PathBuf.from "/b/q\"x/Cargo.toml"))

test "a manifest's name and version are read from its package table alone"
  manifest = "[package]\nname = \"up\"\nversion = \"0.2.0\"\n\n[dependencies]\nname = \"not this\"\n"
  assert_eq (package_field manifest "name") "up"
  assert_eq (package_field manifest "version") "0.2.0"
  assert_eq (package_field "[workspace]\n" "name") ""

test "the cache reads back what it wrote"
  rows = vec ("up".to_string!, "0.1.0".to_string!, PathBuf.from "/x/up")
  assert_eq (read_packages $ &render_packages rows.as_slice!) rows
```
