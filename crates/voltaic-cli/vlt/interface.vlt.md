# Reading interface files

`voltaic semver` and `voltaic diff --semantic` read what a source file publishes through
this page and nowhere else. Today that is the signature sidecar, `<file>.sig`, with the
hashes `voltaic hash --emit` writes beside it in `<file>.hash`; doc 143 §1 makes the
sidecar a versioned interface file holding both. The reader takes either shape, so the
commands read a 3.x sidecar now and a 4.0 interface file once one is written
([doc 143 §1.3](<../../../docs/143 - The Workspace and the Freeze.md#13-the-format-and-its-version>)).

```voltaic
import voltaic_lattice.{Sidecar, read_sidecar}
```

An `Interface` is everything one file publishes. `sidecar` holds the kinds 3.x already
writes, read by Lattice's own reader. The rest are the kinds doc 143 §1.1 adds: the header's
version, the edition, each variant with its owner and arity, each instance, each macro, the
template source and each published definition's hash.

```voltaic
@derive Debug Clone Default PartialEq Eq
pub(crate) data Interface
  pub(crate) version   (Option (u32, u32))
  pub(crate) edition   (Option String)
  pub(crate) sidecar   Sidecar
  pub(crate) variants  (Vec (String, String, usize))
  pub(crate) instances (Vec String)
  pub(crate) macros    (Vec String)
  pub(crate) templates String
  pub(crate) hashes    (Vec (String, String))
```

`read_interface` reads one file's text. A line Lattice's reader skips is offered to
`extra_line`, which knows the kinds 3.x does not write; a line neither knows is skipped, as
doc 143 §1.3 requires of a reader older than the file.

```voltaic
pub(crate) read_interface : &str -> Interface
read_interface text =
  found = Interface
    sidecar: read_sidecar text
    ...Interface.default!
  it = text.lines!
  loop
    Some line = it.next! else break
    trimmed = line.trim!
    | trimmed.starts_with '|' =
      found.templates.push_str trimmed
      found.templates.push '\n'
      ()
    | trimmed.starts_with '#' =
      | found.version.is_none! =
        found.version = version_of trimmed
      ()
    | _                       =
      extra_line found trimmed
      ()
  found

version_of : &str -> Option (u32, u32)
version_of header =
  | header.starts_with "# voltaic 2 signature sidecar" = Some (0, 0)
  | _                                                  =
    rest   = header.strip_prefix "# voltaic interface "
    number = rest.split_whitespace!.next!
    halves = number.split_once '.'
    Some (number_of halves.0, number_of halves.1)

number_of : &str -> Option u32
number_of text = text.parse!.ok!

count_of : &str -> Option usize
count_of text = text.parse!.ok!

extra_line : &mut Interface -> &str -> ()
extra_line found line =
  words : Vec (&str) = line.split_whitespace!.collect!
  | words.len! == 2 and words[0] == "edition" =
    found.edition = Some $ words[1].to_string!
    ()
  | _                                         =
    | words.len! == 3 and words[0] == "hash" =
      found.hashes.push (words[2].to_string!, words[1].to_string!)
      ()
    | _                                      =
      | words.len! == 2 and words[1] == "macro" =
        found.macros.push words[0].to_string!
        ()
      | _                                       =
        | words.len! >= 3 and words[0] == "instance" =
          found.instances.push (words[1..words.len!].join " ")
          ()
        | _                                          =
          | words.len! == 3 and words[1] == "variant" and words[0].split_once '.' is Some path and count_of words[2] is Some arity = found.variants.push (path.0.to_string!, path.1.to_string!, arity)
          ()
        ()
      ()
    ()

test "a 3.x sidecar is version 0"
  assert_eq (version_of "# voltaic 2 signature sidecar — generated, do not edit") (Some (0, 0))

test "an interface file names its version"
  assert_eq (version_of "# voltaic interface 1.3 — generated, do not edit") (Some (1, 3))
  assert_eq (version_of "# a comment") None
```

`read_hashes` reads a `.hash` file, a name and a hash per line separated by a tab.

```voltaic
pub(crate) read_hashes : &str -> Vec (String, String)
read_hashes text =
  found = Vec.new!
  it = text.lines!
  loop
    Some line = it.next! else break
    | line.rsplit_once '\t' is Some halves = found.push (halves.0.to_string!, halves.1.to_string!)
  found
```

`interface_set` reads every interface file under a directory, keyed by the source path
relative to it with the `.sig` dropped, so `vlt/a.vlt.md.sig` is `vlt/a.vlt.md`, sorted.
A `.hash` file beside the source supplies the hashes when the interface file has none.

```voltaic
pub(crate) interface_set : &Path -> Result (Vec (String, Interface)) String
interface_set root =
  | not root.is_dir! = Err $ format "error: {(root.display!)} is not a directory"
  | _                =
    files : Vec PathBuf = Vec.new!
    walk root $ files
    files.sort!
    mut found = Vec.new!
    it = files.iter!
    loop
      Some file = it.next! else break
      shown    = file.display!.to_string!
      text     = (std.fs.read_to_string file).map_err (e -> format "error: cannot read {shown}: {e}")
      mut read = read_interface $ &text
      source   = file.with_extension ""
      hashes   = PathBuf.from $ format "{(source.display!)}.hash"
      | read.hashes.is_empty! and (std.fs.read_to_string $ &hashes) is Ok recorded =
        read.hashes = read_hashes $ &recorded
      relative = (source.strip_prefix root).unwrap_or (&source)
      found.push (relative.display!.to_string!, read)
    Ok found

walk : &Path -> &mut Vec PathBuf -> ()
walk dir found =
  | std.fs.read_dir dir is Ok entries =
    it = entries.flatten!
    loop
      Some entry = it.next! else break
      path = entry.path!
      | path.is_dir!                                  = walk (&path) found
      | path.extension!.is_some_and (e -> e == "sig") = found.push path
    ()
  | _                                 = ()
```
