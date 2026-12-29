# `voltaic hash`

`voltaic hash` prints a content hash for every definition of a source, from the
driver's `hash_files`: a definition's hash changes when it or anything it reaches
changes ([doc 112](<../../../docs/112 - 114 - Content Hashes.md>)). `--emit` writes the
hashes of the definitions another file can reach into the hash section of each file's
interface file, and `--check` fails when that section is stale
([doc 143 §1.7](<../../../docs/143 - The Workspace and the Freeze.md#17-migration-from-3x-sidecars>));
`--json` lists them and `--normalised` prints the normalised text each hash is taken
over.

```voltaic
import serde_json::{Map, Value}
import voltaic_driver::{DefinitionHash, hash_files, hash_sidecar_text, interface_hashes}

import crate::run::usage
import crate::sig_command::{sidecar_path, write_sidecar}
```

`HashArgs` is the parsed command line, and `parse_hash_args` accepts one mode at most and
at least one input.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data HashArgs
  pub(crate) inputs     (Vec PathBuf)
  pub(crate) emit       bool
  pub(crate) check      bool
  pub(crate) json       bool
  pub(crate) normalised bool

pub(crate) parse_hash_args : &[String] -> Result HashArgs String
parse_hash_args args =
  mut inputs     = Vec::new ()
  mut emit       = false
  mut check      = false
  mut json       = false
  mut normalised = false
  mut it = args.iter ()
  loop
    Some arg = it.next () else break
    | arg == "--emit"       =
      emit := true
    | arg == "--check"      =
      check := true
    | arg == "--json"       =
      json := true
    | arg == "--normalised" =
      normalised := true
    | arg.starts_with '-'   =
      help = usage ()
      return Err $ format! \-> "error: unknown flag `{arg}`\n\n{help}"
    | _                     = inputs.push (PathBuf::from arg)
  | usize::from emit + usize::from check + usize::from json + usize::from normalised > 1 =
    return Err $ "error: `--emit`, `--check`, `--json` and `--normalised` are separate modes; pass one of them".to_string ()

  | inputs.is_empty () =
    help = usage ()
    return Err $ format! \-> "error: hash needs at least one .vlt\n\n{help}"
  Ok (HashArgs {
    inputs,
    emit,
    check,
    json,
    normalised,
  })
```

`hash_command` gathers the sources, sorted, and runs the chosen mode. `gather` walks a
directory for `.vlt` and `.vlt.md` files.

```voltaic
pub(crate) hash_command : &[String] -> Result () String
hash_command args =
  parsed    = (parse_hash_args args)?
  mut files = Vec::new ()
  mut it = parsed.inputs.iter ()
  loop
    Some input = it.next () else break
    gather input $ &mut files
  files.sort ()
  | parsed.normalised =
    return normalised_forms files
  found = (hash_files $ files.as_slice ())?
  | parsed.emit  = emit $ found.as_slice ()
  | parsed.check = check $ found.as_slice ()
  | parsed.json  = listing $ found.as_slice ()
  | _            = printed $ found.as_slice ()

gather : &PathBuf -> &mut Vec PathBuf -> ()
gather input found =
  | !input.is_dir () =
    found.push (input.clone ())
    return ()
  Ok entries = std::fs::read_dir input else return ()
  mut it = entries.flatten ()
  loop
    Some entry = it.next () else break
    path = entry.path ()
    | path.is_dir () || path.extension ().is_some_and (\e -> e == "vlt") || voltaic_driver::is_literate (&path) = gather (&path) found
  ()
```

`emit` writes each file's interface file, whose last section holds the hashes, and `check`
compares that section with the hashes the file publishes. The voltaic 3 `<file>.hash` sidecar
is gone; a test's expected hashes are a `.hash.expect` file it compares with `printed`. `printed`
writes one file's sidecar text, or a tab-separated line per definition for several
files, and `listing` and `row` write the JSON list.

```voltaic
emit : &[(PathBuf, Vec DefinitionHash)] -> Result () String
emit found =
  mut it = found.iter ()
  loop
    Some pair = it.next () else break
    file = &pair.0
    (write_sidecar file)?
    shown = sidecar_path file
    println! \-> "{(.display shown)}: {(.len (interface_hashes file))} published hash(es)"
  Ok ()

check : &[(PathBuf, Vec DefinitionHash)] -> Result () String
check found =
  mut stale : Vec String = Vec::new ()
  mut it = found.iter ()
  loop
    Some pair = it.next () else break
    file     = &pair.0
    expected = interface_hashes file
    target   = sidecar_path file
    shown    = target.display ().to_string ()
    | (std::fs::read_to_string $ &target) is Ok recorded && (voltaic_lattice::read_sidecar $ &recorded).hashes == expected =
      continue
    | (std::fs::read_to_string $ &target) is Ok _                                                                          = stale.push (format! \-> "  {shown}'s hash section disagrees with its source")
    | _                                                                                                                    = stale.push (format! \-> "  {shown} is missing")
  | stale.is_empty () =
    println! \-> "{(.len found)} file(s): every interface file's hash section is current"
    return Ok ()
  listed = stale.join "\n"
  Err $ format! \-> "error: stale hash sections:\n{listed}\nrun `voltaic hash --emit` on them\n"

printed : &[(PathBuf, Vec DefinitionHash)] -> Result () String
printed found =
  several = found.len () > 1
  mut it = found.iter ()
  loop
    Some pair = it.next () else break
    file   = &pair.0
    hashes = &pair.1
    shown  = file.display ().to_string ()
    | !several =
      print! \-> "{(hash_sidecar_text (hashes.as_slice ()))}"
      continue
    mut it1 = hashes.iter ()
    loop
      Some one = it1.next () else break
      println! \-> "{shown}\t{one.name}\t{one.hash}"
  Ok ()

listing : &[(PathBuf, Vec DefinitionHash)] -> Result () String
listing found =
  mut rows = Vec::new ()
  mut it = found.iter ()
  loop
    Some pair = it.next () else break
    file   = &pair.0
    hashes = &pair.1
    shown  = file.display ().to_string ()
    mut it1 = hashes.iter ()
    loop
      Some one = it1.next () else break
      rows.push (row (shown.as_str ()) one)
  text = ((serde_json::to_string_pretty $ &Value::Array rows).map_err (\e -> format! \-> "error: cannot write the JSON: {e}"))?
  println! \-> "{text}"
  Ok ()

row : &str -> &DefinitionHash -> Value
row file one =
  mut entry = Map::new ()
  entry.insert ("file".to_string ()) (Value::String $ file.to_string ())
  entry.insert ("name".to_string ()) (Value::String $ one.name.clone ())
  entry.insert ("hash".to_string ()) (Value::String $ one.hash.clone ())
  Value::Object entry

test "hash refuses an empty argument list"
  parsed = parse_hash_args $ &Vec::new ()
  assert! \-> parsed.is_err ()
  assert! \-> parsed.unwrap_err ().contains "at least one"

test "hash takes its modes one at a time"
  args   = vec! \-> "a.vlt".to_string () \-> "--emit".to_string () \-> "--check".to_string ()
  parsed = parse_hash_args $ args.as_slice ()
  assert! \-> parsed.is_err ()
  assert! \-> parsed.unwrap_err ().contains "separate modes"

test "hash reads its flags and paths"
  args   = vec! \-> "a.vlt".to_string () \-> "--json".to_string () \-> "b.vlt".to_string ()
  parsed = (parse_hash_args $ args.as_slice ()).expect "should parse"
  assert! \-> parsed.json
  assert! \-> !parsed.emit && !parsed.check
  assert_eq! \-> parsed.inputs.len () \-> 2

test "an unknown flag is refused rather than taken as a path"
  args   = vec! \-> "--nope".to_string ()
  parsed = parse_hash_args $ args.as_slice ()
  assert! \-> parsed.is_err ()
  assert! \-> parsed.unwrap_err ().contains "unknown flag"
```

`normalised_forms` prints each definition's name and its normalised text.

```voltaic
normalised_forms : Vec PathBuf -> Result () String
normalised_forms files =
  mut it = files.iter ()
  loop
    Some file = it.next () else break
    shown = file.display ().to_string ()
    raw   = ((std::fs::read_to_string file).map_err (\e -> format! \-> "error: cannot read {shown}: {e}"))?
    text  = voltaic_driver::voltaic_text file raw
    found = ((voltaic_driver::normalise_at file (text.as_str ())).map_err (\e -> format! \-> "error: {shown} does not parse: {e}"))?
    mut it1 = found.iter ()
    loop
      Some one = it1.next () else break
      println! \-> "{one.name}\n  {one.text}"
  Ok ()
```
