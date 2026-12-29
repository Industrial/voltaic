# A git revision's sources, beside the work tree

`voltaic semver --base` and `voltaic diff --semantic` compare the work tree with a git
revision, and both read the revision's side with the current compiler, so a compiler
change never reads as a change to the code
([doc 143 §2.2](<../../../docs/143 - The Workspace and the Freeze.md#22-the-command-and-what-happens-to-sig---semver>)).
This page writes the revision's copy of some paths into a scratch directory under
`target/voltaic/`, and lists and reads the sources on either side.

```voltaic
import std::process::Command
```

`git` runs git in a directory and answers its standard output, or its standard error as
the message when it fails. `repository_root` is the top of the work tree holding a path.

```voltaic
pub(crate) git : &Path -> &[&str] -> Result String String
git dir args =
  shown = args.join " "
  out   = ((((Command::new "git").args args).current_dir dir).output ().map_err (\e -> format! \-> "error: cannot run git {shown}: {e}"))?
  | !out.status.success () =
    complaint = String::from_utf8_lossy $ &out.stderr
    return Err $ format! \-> "error: git {shown} failed: {(.trim complaint)}"
  Ok $ (String::from_utf8_lossy $ &out.stdout).to_string ()

pub(crate) repository_root : &Path -> Result PathBuf String
repository_root path =
  start =
    | path.is_dir () = path.to_path_buf ()
    | _              = path.parent ().map_or (PathBuf::from ".") (\p -> p.to_path_buf ())
  dir = (start.canonicalize ().map_err (\e -> format! \-> "error: cannot read {(start.display ())}: {e}"))?
  top = (git (&dir) $ &["rev-parse", "--show-toplevel"])?
  Ok $ PathBuf::from $ top.trim ()
```

`checkout_base` writes the revision's copy of each relative path under
`<root>/target/voltaic/<purpose>/base/`, replacing what an earlier run left, and answers that
directory. It goes through `git archive`, so the index and the work tree are never
touched. A path the revision does not have is left out, as an added file has no base.
The scratch directory sits inside the work tree so that a source in it resolves another
crate's sidecars as it does in place (`workspace_above`).

```voltaic
pub(crate) checkout_base : &Path -> &str -> &str -> &[String] -> Result PathBuf String
checkout_base root purpose revision paths =
  scratch = root.join (format! \-> "target/voltaic/{purpose}/base")
  | scratch.exists () = ((std::fs::remove_dir_all $ &scratch).map_err (\e -> format! \-> "error: cannot clear {(scratch.display ())}: {e}"))?

  ((std::fs::create_dir_all $ &scratch).map_err (\e -> format! \-> "error: cannot create {(scratch.display ())}: {e}"))?
  listed = (git root $ &["ls-tree", "-r", "--name-only", revision])?
  present : Vec (&str) = (listed.lines ().filter (\line -> paths.iter ().any (\p -> *line == p.as_str () || line.starts_with (&format! \-> "{p}/")))).collect ()
  | present.is_empty () =
    return Ok scratch
  archive = scratch.join "base.tar"
  shown = archive.display ().to_string ()
  mut args : Vec (&str) = vec! \-> "archive" \-> "--format=tar" \-> "-o" \-> shown.as_str () \-> revision \-> "--"
  args.extend (present.iter ().copied ())
  (git root $ args.as_slice ())?
  scratch_shown = scratch.display ().to_string ()
  out           = (((Command::new "tar").args (["-xf", shown.as_str (), "-C", scratch_shown.as_str ()])).output ().map_err (\e -> format! \-> "error: cannot run tar: {e}"))?
  | !out.status.success () =
    return Err $ format! \-> "error: cannot unpack {shown}: {(String::from_utf8_lossy (&out.stderr))}"
  ((std::fs::remove_file $ &archive).map_err (\e -> format! \-> "error: cannot remove {shown}: {e}"))?
  Ok scratch
```

`sources_under` lists the Voltaic sources under a directory, sorted, leaving out the
scratch directories under `target/`.

```voltaic
pub(crate) sources_under : &Path -> Vec PathBuf
sources_under dir =
  mut found = Vec::new ()
  collect_sources dir $ &mut found
  found.sort ()
  found

collect_sources : &Path -> &mut Vec PathBuf -> ()
collect_sources dir found =
  Ok entries = std::fs::read_dir dir else return ()
  mut it = entries.flatten ()
  loop
    Some entry = it.next () else break
    path = entry.path ()
    | path.is_dir () && path.file_name ().is_some_and (\n -> n == "target" || n == ".git") =
      continue
    | path.is_dir ()                                                                       = collect_sources (&path) found
    | voltaic_driver::is_voltaic $ &path                                                   = found.push path
  ()
```
