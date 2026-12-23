# `voltaic watch`

`watch_command` builds a file, or every source in a directory, and then again after each
change, until it is stopped. A failed build is reported and the watch goes on. The
design is [doc 17](<../../../docs/17 - 12 - Watcher.md>).

```voltaic
@!voltaic::propagate

import std::sync::mpsc

import notify::event::ModifyKind
import notify::{EventKind, RecursiveMode, Watcher}

import crate::build_command::build_command
```

`watch_command` builds once, watches the target's directory, and also watches each
schema file a source reads from outside that directory. A change to a relevant file
rebuilds the target.

```voltaic
pub(crate) watch_command : &[String] -> Result () String
watch_command args =
  input  = (args.iter ().find (\a -> !a.starts_with '-')).ok_or_else (\-> "error: no input file\n\n`voltaic watch` takes a .vlt file or a directory.".to_string ())
  target = (Target::resolve $ Path::new input)?
  plain  = args.iter ().any (== "--plain")

  ~report (&target) plain

  channel = mpsc::channel ()
  tx          = channel.0
  rx          = channel.1
  mut watcher = (notify::recommended_watcher $ move \event -> drop $ tx.send event).map_err (\e -> format! \-> "error: cannot start the file watcher: {e}")

  dir_shown = target.dir.display ().to_string ()
  watched = watcher.watch (&target.dir) RecursiveMode::Recursive
  (watched.map_err (\e -> format! \-> "error: cannot watch {dir_shown}: {e}"))?
  mut schemas = (schemas_of $ &target).into_iter ()
  loop
    Some schema = schemas.next () else break
    shown = schema.display ().to_string ()
    ((watcher.watch (&schema) RecursiveMode::NonRecursive).map_err (\e -> format! \-> "error: cannot watch {shown}: {e}"))?

  eprintln! \-> "watching {dir_shown} — press ctrl-c to stop"

  mut it = rx.into_iter ()
  loop
    Some received = it.next () else break
    | received is Ok event =
      | is_change (&event.kind) && event.paths.iter ().any (\p -> is_relevant p) = ~report (&target) plain
    | received is Err e    = eprintln! \-> "error: the file watcher reported: {e}"

  Ok ()
```

`schemas_of` lists the files outside the watched directory that the sources name, which
the driver reports with `watched_by`.

```voltaic
pub(crate) schemas_of : &Target -> Vec PathBuf
schemas_of target =
  inside = target.dir.canonicalize ().unwrap_or_else (\_ -> target.dir.clone ())
  watched : Vec String =
    | &target.file is Some file = vec! \-> file.display ().to_string ()
    | &target.file is None      = sources $ &target.dir
  mut found : Vec PathBuf = Vec::new ()
  mut it = watched.iter ()
  loop
    Some source = it.next () else break
    mut each = (voltaic_driver::watched_by $ Path::new source).into_iter ()
    loop
      Some schema = each.next () else break
      | !schema.starts_with (&inside) && !found.contains (&schema) = found.push schema
  found
```

`is_change` counts creating, removing, writing and renaming a file, and an event the
watcher cannot classify, as a change; reading a file or touching its metadata is not.

```voltaic
pub(crate) is_change : &EventKind -> bool
is_change kind =
  | kind is EventKind::Create _ or EventKind::Remove _ = true
  | kind is EventKind::Any or EventKind::Other         = true
  | kind is EventKind::Modify inner                    =
    | inner is ModifyKind::Data _ or ModifyKind::Name _ = true
    | _                                                 = false
  | kind is EventKind::Access _                        = false

test "reading a file is not a change"
  assert! \-> !is_change (&EventKind::Access (notify::event::AccessKind::Open notify::event::AccessMode::Any))
  assert! \-> !is_change (&EventKind::Access notify::event::AccessKind::Read)
  assert! \-> !is_change (&EventKind::Access (notify::event::AccessKind::Close notify::event::AccessMode::Read))
  assert! \-> !is_change (&EventKind::Access notify::event::AccessKind::Any)

test "writing data is a change"
  assert! \-> is_change $ &EventKind::Modify (ModifyKind::Data notify::event::DataChange::Any)
  assert! \-> is_change $ &EventKind::Modify (ModifyKind::Data notify::event::DataChange::Content)

test "renaming is a change"
  assert! \-> is_change $ &EventKind::Modify (ModifyKind::Name notify::event::RenameMode::To)
  assert! \-> is_change $ &EventKind::Modify (ModifyKind::Name notify::event::RenameMode::Both)

test "creating and removing are changes"
  assert! \-> is_change $ &EventKind::Create notify::event::CreateKind::File
  assert! \-> is_change $ &EventKind::Remove notify::event::RemoveKind::File

test "metadata alone is not a change"
  assert! \-> !is_change (&EventKind::Modify (ModifyKind::Metadata notify::event::MetadataKind::Any))
  assert! \-> !is_change (&EventKind::Modify (ModifyKind::Metadata notify::event::MetadataKind::AccessTime))

test "an unknown kind is treated as a change"
  assert! \-> is_change $ &EventKind::Any
  assert! \-> is_change $ &EventKind::Other
```

`is_relevant` accepts a `.vlt`, a literate page or a schema file a source provides, and
ignores the temporary files editors write while saving.

```voltaic
pub(crate) is_relevant : &Path -> bool
is_relevant path =
  Some name = path.file_name ().map (\n -> n.to_string_lossy ().to_string ()) else return false

  | name == "4913" || name.ends_with '~' || name.starts_with ".#" || name.starts_with '#' && name.ends_with '#' =
    return false

  extension = path.extension ().map (\e -> e.to_string_lossy ().to_string ())
  | extension.as_deref () is Some e = (e == "vlt" || voltaic_driver::is_literate path || voltaic_driver::is_schema path && !name.ends_with ".skel.json") && !name.starts_with '.'
  | _                               = false

test "a vlt file is relevant"
  assert! \-> is_relevant $ Path::new "src/main.vlt"
  assert! \-> is_relevant $ Path::new "main.vlt"

test "a literate file is relevant"
  assert! \-> is_relevant $ Path::new "docs/tour.vlt.md"
  assert! \-> !is_relevant (Path::new ".tour.vlt.md")

test "a provided schema is relevant"
  assert! \-> is_relevant $ Path::new "schema/app.sql"
  assert! \-> !is_relevant (Path::new "schema/.app.sql")
  assert! \-> is_relevant $ Path::new "schema/app.json"
  assert! \-> !is_relevant (Path::new "out/main.skel.json")

test "another extension is not"
  mut it = ["main.rs", "main.vrs", "Cargo.toml", "README.md", "main"].into_iter ()
  loop
    Some name = it.next () else break
    assert! \-> !is_relevant (Path::new name) \-> "{name}"

test "the generated output is not relevant"
  assert! \-> !is_relevant (Path::new "main.vrs")
  assert! \-> !is_relevant (Path::new "main.vrs.map")

test "editor temporaries are ignored"
  mut it = ["4913", "main.vlt~", ".main.vlt.swp", ".\#main.vlt", "\#main.vlt\#", ".main.vlt"].into_iter ()
  loop
    Some name = it.next () else break
    assert! \-> !is_relevant (Path::new name) \-> "{name} should be ignored"

test "a path with no file name is not relevant"
  assert! \-> !is_relevant (Path::new "/")
  assert! \-> !is_relevant (Path::new "..")

test "an unfamiliar name still compiles if it is a vlt"
  assert! \-> is_relevant $ Path::new "weird-editor-artifact.vlt"
```

`report` builds the target, and `run_build` runs `voltaic build` on one source and says
whether it built. `sources` lists a directory's sources, sorted.

```voltaic
pub(crate) report : &Target -> bool -> ()
report target plain =
  | &target.file is Some file =
    shown = file.display ().to_string ()
    run_build (&shown) plain
  | &target.file is None      =
    mut it = (sources $ &target.dir).into_iter ()
    loop
      Some source = it.next () else break
      run_build (&source) plain
  ()

pub(crate) run_build : &str -> bool -> ()
run_build input plain =
  mut args = vec! \-> input.to_string ()
  | plain = args.push ("--plain".to_string ())

  | (build_command $ &args) is Ok _        = eprintln! \-> "built {input}"
  | (build_command $ &args) is Err message = eprintln! \-> "{message}"
  ()

pub(crate) sources : &Path -> Vec String
sources dir =
  Ok entries = std::fs::read_dir dir else return Vec::new ()
  mut found : Vec String = ((((entries.filter_map Result::ok).map (\e -> e.path ())).filter (\p -> p.is_file () && (p.extension ().is_some_and (\x -> x == "vlt") || voltaic_driver::is_literate p))).map (\p -> p.display ().to_string ())).collect ()
  found.sort ()
  found

test "finds and sorts vlt files"
  pid = std::process::id ()
  dir = (std::env::temp_dir ()).join (format! \-> "voltaic-watch-src-{pid}")
  .expect "should create" $ std::fs::create_dir_all $ &dir
  mut it = ["b.vlt", "a.vlt", "ignored.rs"].into_iter ()
  loop
    Some name = it.next () else break
    .expect "should write" $ std::fs::write (dir.join name) "main : ()\nmain =\n  println! \\-> \"#{{1}}\"\n"

  found = sources $ &dir
  assert_eq! \-> found.len () \-> 2 \-> "{found | ?}"
  assert! \-> found[0].ends_with "a.vlt" && found[1].ends_with "b.vlt" \-> "{found | ?}"

  _dropped = (std::fs::remove_dir_all $ &dir).ok ()

test "an unreadable directory yields nothing"
  found = sources $ std::path::Path::new "/nonexistent/voltaic"
  assert! \-> found.is_empty ()
```

A `Target` is the directory to watch and, when one file was named, that file.
`Target::resolve` takes a directory whole and a file through its parent, and refuses a
path that does not exist.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data Target
  pub(crate) dir  PathBuf
  pub(crate) file (Option PathBuf)

pub(crate) Target::resolve : &Path -> Result Self String
Target::resolve arg =
  | arg.is_dir () =
    return Ok (Target {
      dir = arg.to_path_buf (),
      file = None,
    })

  | !arg.exists () =
    shown = arg.display ().to_string ()
    return Err $ format! \-> "error: {shown} does not exist\n\n`voltaic watch` takes a .vlt file or a directory of them."

  parent = arg.parent ().filter (\p -> !p.as_os_str ().is_empty ())
  dir = (parent.unwrap_or (Path::new ".")).to_path_buf ()
  Ok (Target {
    dir,
    file = Some $ arg.to_path_buf (),
  })
```

`Dir` is a scratch directory for the tests below, removed when dropped.

```voltaic
@cfg test
newtype Dir = Dir PathBuf

@cfg test
static NEXT : std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new 0

@cfg test
instance Dir
  new : &str -> Self
  new tag =
    n   = NEXT.fetch_add 1 std::sync::atomic::Ordering::Relaxed
    pid = std::process::id ()
    dir = (std::env::temp_dir ()).join (format! \-> "voltaic-target-{tag}-{pid}-{n}")
    .expect "should create" $ std::fs::create_dir_all $ &dir
    Dir dir

@cfg test
instance Drop Dir
  drop : &mut Self -> ()
  drop it =
    _dropped = (std::fs::remove_dir_all $ &it.0).ok ()
    ()

test "a directory is watched whole"
  dir    = Dir::new "whole"
  target = .expect "should resolve" $ Target::resolve $ &dir.0
  assert_eq! \-> target.dir \-> dir.0
  assert_eq! \-> target.file \-> None \-> "a directory compiles all of itself"

test "a file is watched through its parent"
  dir  = Dir::new "parent"
  file = dir.0.join "main.vlt"
  .expect "should write" $ std::fs::write (&file) "main : ()\nmain =\n  println! \\-> \"#{{1}}\"\n"

  target = .expect "should resolve" $ Target::resolve $ &file
  assert_eq! \-> target.dir \-> dir.0 \-> "the parent directory is what is watched"
  assert_eq! \-> target.file \-> Some file

test "a missing path is an error that says what is accepted"
  err = .expect_err "should fail" $ Target::resolve $ Path::new "/nonexistent/main.vlt"
  assert! \-> err.contains "does not exist" \-> "{err}"
  assert! \-> err.contains ".vlt file or a directory" \-> "{err}"

test "a bare filename resolves to the current directory"
  dir  = Dir::new "bare"
  file = dir.0.join "main.vlt"
  .expect "should write" $ std::fs::write (&file) "main : ()\nmain =\n  println! \\-> \"#{{1}}\"\n"

  previous = .expect "a cwd" $ std::env::current_dir ()
  .expect "should chdir" $ std::env::set_current_dir $ &dir.0
  target = .expect "should resolve" $ Target::resolve $ Path::new "main.vlt"
  .expect "should restore" $ std::env::set_current_dir previous

  assert_eq! \-> target.dir \-> Path::new "." \-> "not the empty path"
```
