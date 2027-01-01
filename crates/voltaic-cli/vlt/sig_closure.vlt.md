# `voltaic sig --deny` over the dependency closure

[`--deny`](sig_command.vlt.md) refuses a definition whose row carries an effect, and with
`--closure <Cargo.toml>` it refuses one anywhere in the crate's dependency closure too. Each
dependency's source is lifted with `voltaic_lift`, its rows are inferred by
[`voltaic_driver::certify`](../../voltaic-driver/vlt/certificate.vlt.md), and the
certificate is cached by package, version, features and source text. Whatever could not be
lifted counts as unknown and fails the gate, naming the item, unless a vouch file names it.
The design and its limits are
[doc 93 §10.20](<../../../docs/93 - 95 - Effect Rows.md#1020-the-gate-crosses-the-cratesio-boundary-industrialvoltaic533>).

```voltaic
import std.path.Path
import std.process.Command

import serde_json.Value
import voltaic_driver.{Certificate, Certified}
```

`Closure` is the part of the command line this page reads: the manifest whose closure is
checked, the vouch file, and the directory certificates are cached in. `closure_args` takes
those three flags out of the arguments and leaves the rest for `parse_sig_args`.

```voltaic
@derive Debug Clone PartialEq Eq Default
pub(crate) data Closure
  pub(crate) manifest (Option PathBuf)
  pub(crate) vouch    (Option PathBuf)
  pub(crate) cache    (Option PathBuf)

pub(crate) closure_args : &[String] -> Result (Closure, Vec String) String
closure_args args =
  manifest : Option PathBuf = None
  vouch : Option PathBuf = None
  cache : Option PathBuf = None
  rest : Vec String = Vec.new!
  pending = String.new!
  each = args.iter!
  loop
    Some arg = each.next! else break
    | pending == "--closure"                                     =
      manifest = Some $ PathBuf.from arg
      pending  = String.new!
    | pending == "--vouch"                                       =
      vouch   = Some $ PathBuf.from arg
      pending = String.new!
    | pending == "--cache"                                       =
      cache   = Some $ PathBuf.from arg
      pending = String.new!
    | arg == "--closure" or arg == "--vouch" or arg == "--cache" =
      pending = arg.clone!
    | _                                                          = rest.push arg.clone!
  denies = rest.iter!.any (a -> a == "--deny")
  | not pending.is_empty!                                    = Err $ format "error: `{pending}` needs a path"
  | manifest.is_none! and (vouch.is_some! or cache.is_some!) = Err $ "error: `--vouch` and `--cache` work only with `--closure`".to_string!
  | manifest.is_some! and not denies                         = Err $ "error: `--closure` widens `--deny` to the dependencies, so it needs `--deny`".to_string!
  | _                                                        = Ok (Closure manifest: manifest vouch: vouch cache: cache, rest)
```

`closure_gate` runs after the crate's own gate and joins the two verdicts: with no
`--closure` the crate's own verdict stands, and otherwise either one failing fails the
command.

```voltaic
pub(crate) closure_gate : Result () String -> &[String] -> &Closure -> Result () String
closure_gate own denied closure =
  | &closure.manifest is Some manifest =
    found = ~offences manifest closure denied
    shown = denied.join ", "
    | found is Err why = Err why
    | found == Ok 0    = own
    | own is Err why   = Err $ format "{why}\n{(closure_refusal (found.unwrap_or 0) (&shown))}"
    | _                = Err $ closure_refusal (found.unwrap_or 0) $ &shown
  | _                                  = own

closure_refusal : usize -> &str -> String
closure_refusal count shown = format "error: {count} item(s) in the dependency closure carry an effect `--deny {shown}` refuses, or have a row Voltaic could not read"
```

`offences` checks every package of the closure: an item whose row carries a denied effect
is refused, an item whose row is unknown is refused unless a vouch names it, and a vouched
item is listed with its reason. A vouch that matched nothing is reported, so a stale vouch
file does not go unnoticed.

```voltaic
offences : &PathBuf -> &Closure -> &[String] -> Result usize String
offences manifest closure denied =
  metadata      = cargo_metadata manifest
  packages      = closure_of $ &metadata
  vouches       = vouches_of $ &closure.vouch
  default_cache = (PathBuf.from (metadata["target_directory"].as_str!.unwrap_or "target")).join "voltaic"
  store =
    | &closure.cache is Some dir = dir.clone!
    | _                          = default_cache.join "certificates"
  used : Vec usize = Vec.new!
  offending        = 0
  each = packages.iter!
  loop
    Some package = each.next! else break
    certificate = certified package (&store)
    items = certificate.items.iter!
    loop
      Some item = items.next! else break
      named : Vec String = (item.row.iter!.filter (l -> denied.contains l)).cloned!.collect!
      vouched            = vouches.iter!.position (v -> v.covers package item)
      | not named.is_empty!                        =
        eprintln "{package.name} {package.version} {item.file}: `{item.name}` has {(named.join " + ")}, which `--deny` refuses"
        offending += 1
      | item.unknown.is_some! and vouched.is_some! =
        at  = vouched.unwrap_or 0
        why = &vouches[at]
        print "vouched: {package.name} {package.version} {item.file}: `{item.name}`: {why.reason} ({why.source}:{why.line})"
        used.push at
      | &item.unknown is Some why                  =
        eprintln "{package.name} {package.version} {item.file}: `{item.name}` has a row Voltaic could not read: {why}"
        offending += 1
      | _                                          = ()
  stale = vouches.iter!.enumerate!
  loop
    Some pair = stale.next! else break
    | not used.contains (&pair.0) = eprintln "note: {pair.1.source}:{pair.1.line}: the vouch for {pair.1.package} `{pair.1.item}` matched nothing in the closure"
  print "closure: {(packages.len!)} package(s) checked"
  Ok offending
```

`cargo_metadata` asks cargo for the resolved graph, offline, so no registry is reached.
`closure_of` walks it from the root package along the normal dependencies, the ones whose
code runs in the built crate, and reads each package's name, version, enabled features and
the directory of its library's source. A build dependency, a dev dependency and a
procedural macro run only while building, so they are left out.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data Package
  pub(crate) name     String
  pub(crate) version  String
  pub(crate) features (Vec String)
  pub(crate) dir      PathBuf
  pub(crate) src      PathBuf

cargo_metadata : &PathBuf -> Result Value String
cargo_metadata manifest =
  shown = manifest.display!.to_string!
  cargo =
    | std.env.var_os "CARGO" is Some chosen = PathBuf.from chosen
    | _                                     = PathBuf.from "cargo"
  ran = ((((Command.new (&cargo)).args (["metadata", "--format-version", "1", "--offline", "--color", "never", "--manifest-path"])).arg manifest).stdin std.process.Stdio.null!).output!
  out = ran.map_err (e -> format "error: cannot run cargo to read {shown}: {e}")
  | not out.status.success! = Err $ format "error: `cargo metadata` failed on {shown}:\n{(String.from_utf8_lossy (&out.stderr))}"
  | _                       = (serde_json.from_slice (&out.stdout)).map_err (e -> format "error: `cargo metadata` printed no JSON for {shown}: {e}")

pub(crate) closure_of : &Value -> Result (Vec Package) String
closure_of metadata =
  root = metadata["resolve"]["root"].as_str!.unwrap_or ""
  nodes = metadata["resolve"]["nodes"].as_array!.map_or Vec.new! (n -> n.clone!)
  listed = metadata["packages"].as_array!.map_or Vec.new! (p -> p.clone!)
  seen : Vec String = vec root.to_string!
  queue : Vec String = vec root.to_string!
  found : Vec Package = Vec.new!
  loop
    Some id = queue.pop! else break
    | nodes.iter!.find (n -> n["id"].as_str! == Some id.as_str!) is Some node =
      deps = node["deps"].as_array!.map_or Vec.new! (d -> d.clone!)
      each = deps.iter!
      loop
        Some dep = each.next! else break
        named = dep["pkg"].as_str!.unwrap_or ""
        | runs_in_the_crate dep and not seen.contains (&named.to_string!) =
          seen.push named.to_string!
          queue.push named.to_string!
      | id != root and package_of listed.as_slice! (&id) node is Some package = found.push package
  | root.is_empty! = Err $ "error: `cargo metadata` named no root package; give `--closure` a package's Cargo.toml, not a virtual workspace's".to_string!
  | _              =
    found.sort_by (a b -> (&a.name, &a.version).cmp (&(&b.name, &b.version)))
    Ok found

runs_in_the_crate : &Value -> bool
runs_in_the_crate dep =
  | dep["dep_kinds"].as_array! is Some kinds = kinds.iter!.any (k -> k["kind"].is_null!)
  | _                                        = true

package_of : &[Value] -> &str -> &Value -> Option Package
package_of listed id node = 'done
  Some package = listed.iter!.find (p -> p["id"].as_str! == Some id) else break 'done None
  targets = package["targets"].as_array!.map_or Vec.new! (t -> t.clone!)
  Some library = targets.iter!.find (t -> has_kind t "lib" or has_kind t "rlib") else break 'done None
  Some source = library["src_path"].as_str! else break 'done None
  Some manifest = package["manifest_path"].as_str! else break 'done None
  Some dir = (Path.new manifest).parent! else break 'done None
  Some src = (Path.new source).parent! else break 'done None
  enabled  = node["features"].as_array!.map_or Vec.new! (f -> f.clone!)
  features = (enabled.iter!.filter_map (f -> f.as_str!.map (s -> s.to_string!))).collect! : Vec String
  | targets.iter!.any (t -> has_kind t "proc-macro") = None
  | _                                                = Some (Package
    name: (package["name"].as_str!.unwrap_or "").to_string!
    version: (package["version"].as_str!.unwrap_or "").to_string!
    features: features
    dir: dir.to_path_buf!
    src: src.to_path_buf!)

has_kind : &Value -> &str -> bool
has_kind target kind = target["kind"].as_array!.is_some_and (ks -> ks.iter!.any (k -> k.as_str! == Some kind))
```

`certified` gives a package's certificate. It reads every `.rs` file under the library's
source directory, keys the certificate on them, and reads it from the cache when one is
there; otherwise it lifts each file, keeps the lifted `.vlt` beside the certificate so a
human can read what was inferred, and certifies it. A file that does not lift, or whose
lifted form does not build back to the same Rust, is one unknown item.

```voltaic
certified : &Package -> &Path -> Result Certificate String
certified package store =
  files   = rust_files $ &package.src
  sources = sources_of package files.as_slice!
  key     = voltaic_driver.certificate_key (&package.name) (&package.version) package.features.as_slice! sources.as_slice!
  short   = (key.get (0..16)).unwrap_or (&key)
  dir     = store.join (format "{package.name}-{package.version}-{short}")
  path    = dir.join "certificate.txt"
  shown_features =
    | package.features.is_empty! = String.new!
    | _                          = format " ({(package.features.join ", ")})"
  | (std.fs.read_to_string $ &path).ok!.and_then (t -> voltaic_driver.read_certificate (&t)) is Some cached =
    print "closure: {package.name} {package.version}{shown_features}: certificate cached in {(dir.display!)}"
    Ok cached
  | _                                                                                                       =
    items : Vec Certified = Vec.new!
    each = sources.iter!
    loop
      Some pair = each.next! else break
      items.extend (certified_file (&dir) (&pair.0) $ &pair.1)
    certificate = Certificate
      package: package.name.clone!
      version: package.version.clone!
      features: package.features.clone!
      items: items
    written = voltaic_driver.certificate_text $ &certificate
    saved   = ~save (&dir) (&path) (&written)
    print "closure: {package.name} {package.version}{shown_features}: lifted {(sources.len!)} file(s) into {(dir.display!)}"
    saved.map (_ -> certificate)

save : &Path -> &Path -> &str -> Result () String
save dir path text = ((std.fs.create_dir_all dir).and_then (_ -> std.fs.write path text)).map_err (e -> format "error: cannot write {(path.display!)}: {e}")

sources_of : &Package -> &[PathBuf] -> Result (Vec (String, String)) String
sources_of package files = (files.iter!.map (f -> source_of package f)).collect!

certified_file : &Path -> &str -> &str -> Vec Certified
certified_file dir relative source =
  target = (dir.join relative).with_extension "vlt"
  lifted = ~voltaic_lift.lift source (&target)
  | lifted is Err why                       = vec $ voltaic_driver.whole_file relative (&format "it does not lift: {why}")
  | lifted is Ok done and not done.verified = vec $ voltaic_driver.whole_file relative "its lifted form does not build back to the same Rust"
  | lifted is Ok done                       =
    written = target.parent!.is_none_or (parent -> (std.fs.create_dir_all parent).is_ok!) and (std.fs.write (&target) (&done.text)).is_ok!
    | written = voltaic_driver.certify relative (&target) (&done.text)
    | _       = vec $ voltaic_driver.whole_file relative "its lifted form could not be written to the cache"

source_of : &Package -> &PathBuf -> Result (String, String) String
source_of package file =
  relative = (file.strip_prefix (&package.dir)).map_or (file.display!.to_string!) (r -> r.display!.to_string!)
  text     = (std.fs.read_to_string file).map_err (e -> format "error: cannot read {(file.display!)}: {e}")
  Ok (relative, text)

rust_files : &Path -> Vec PathBuf
rust_files dir =
  found : Vec PathBuf = Vec.new!
  | std.fs.read_dir dir is Ok entries =
    each = entries.flatten!
    loop
      Some entry = each.next! else break
      path = entry.path!
      | path.is_dir!                                 = found.extend (rust_files $ &path)
      | path.extension!.is_some_and (e -> e == "rs") = found.push path
      | _                                            = ()
  found.sort!
  found
```

A `Vouch` is one line of a vouch file: a package, a version or `*` for any, an item in
backquotes as the refusal names it, and the reason, which may not be empty. `vouches_of`
reads the file `--vouch` names, and `read_vouches` the lines in it, with `#` starting a
comment line; a line it cannot read is refused rather than skipped.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data Vouch
  pub(crate) package String
  pub(crate) version String
  pub(crate) item    String
  pub(crate) reason  String
  pub(crate) source  String
  pub(crate) line    usize

  pub(crate) covers : &Self -> &Package -> &Certified -> bool
  covers held certified = package == held.name and (version == "*" or version == held.version) and item == certified.name

vouches_of : &Option PathBuf -> Result (Vec Vouch) String
vouches_of chosen =
  | chosen is Some path =
    shown = path.display!.to_string!
    text  = (std.fs.read_to_string path).map_err (e -> format "error: cannot read the vouch file {shown}: {e}")
    read_vouches (&shown) $ &text
  | _                   = Ok Vec.new!

pub(crate) read_vouches : &str -> &str -> Result (Vec Vouch) String
read_vouches shown text =
  rows = (text.lines!.enumerate!.filter (pair -> not (pair.1.trim!.is_empty! or pair.1.trim!.starts_with '#'))).collect! : Vec (usize, &str)
  (rows.iter!.map (pair -> vouch_line shown (pair.0 + 1) pair.1.trim!)).collect!

vouch_line : &str -> usize -> &str -> Result Vouch String
vouch_line shown line text =
  shape   = format "error: {shown}:{line}: a vouch reads `<package> <version or *> `<item>` <reason>`"
  first   = text.split_once ' '
  second  = first.and_then (p -> p.1.trim_start!.split_once ' ')
  quoted  = second.and_then (p -> p.1.trim_start!.strip_prefix '`')
  closing = quoted.and_then (q -> q.split_once '`')
  | first.is_none! or second.is_none! or closing.is_none! = Err shape
  | _                                                     =
    package = first.map_or "" (p -> p.0)
    version = second.map_or "" (p -> p.0)
    item    = closing.map_or "" (p -> p.0)
    reason  = closing.map_or "" (p -> p.1.trim!)
    | reason.is_empty! = Err $ format "error: {shown}:{line}: the vouch for {package} `{item}` gives no reason, and a vouch is a reviewed claim that needs one"
    | _                = Ok (Vouch
      package: package.to_string!
      version: version.to_string!
      item: item.to_string!
      reason: reason.to_string!
      source: shown.to_string!
      line: line)

test "the closure flags are taken out and the rest is left for parse_sig_args"
  args  = vec "--deny".to_string! "panic".to_string! "--closure".to_string! "Cargo.toml".to_string! "a.vlt".to_string!
  split = (closure_args $ args.as_slice!).expect "should parse"
  assert_eq split.0.manifest (Some $ PathBuf.from "Cargo.toml")
  assert_eq split.1 (vec "--deny".to_string! "panic".to_string! "a.vlt".to_string!)

test "closure without deny is refused rather than ignored"
  args = vec "--closure".to_string! "Cargo.toml".to_string! "a.vlt".to_string!
  assert $ (closure_args $ args.as_slice!).unwrap_err!.contains "needs `--deny`"

test "a vouch needs a reason"
  found = read_vouches "v.txt" "tinydep 0.1.0 `fn raw`\n"
  assert $ found.unwrap_err!.contains "gives no reason"

test "a vouch line names its package, version, item and reason"
  found = (read_vouches "v.txt" "# reviewed\ntinydep * `unsafe fn raw` reads within bounds\n").expect "should read"
  assert_eq found.len! 1
  assert_eq found[0].item "unsafe fn raw"
  assert_eq found[0].version "*"
  assert_eq found[0].line 2
```
