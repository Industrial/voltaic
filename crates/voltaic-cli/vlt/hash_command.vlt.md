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
import serde_json.{Map, Value}
import voltaic_driver.{DefinitionHash, hash_files, hash_sidecar_text, interface_hashes}

import crate.run.usage
import crate.sig_command.{sidecar_path, write_sidecar}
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
  mut parsed = HashArgs inputs: Vec.new! emit: false check: false json: false normalised: false
  (args.iter!.try_for_each (arg -> hash_arg arg $ &mut parsed))?
  | usize.from parsed.emit + usize.from parsed.check + usize.from parsed.json + usize.from parsed.normalised > 1 = Err $ "error: `--emit`, `--check`, `--json` and `--normalised` are separate modes; pass one of them".to_string!
  | parsed.inputs.is_empty!                                                                                      =
    help = usage!
    Err $ format "error: hash needs at least one .vlt\n\n{help}"
  | _                                                                                                            = Ok parsed

hash_arg : &String -> &mut HashArgs -> Result () String
hash_arg arg parsed =
  | arg == "--emit"       =
    parsed.emit = true
    Ok ()
  | arg == "--check"      =
    parsed.check = true
    Ok ()
  | arg == "--json"       =
    parsed.json = true
    Ok ()
  | arg == "--normalised" =
    parsed.normalised = true
    Ok ()
  | arg.starts_with '-'   =
    help = usage!
    Err $ format "error: unknown flag `{arg}`\n\n{help}"
  | _                     =
    parsed.inputs.push (PathBuf.from arg)
    Ok ()
```

`hash_command` gathers the sources, sorted, and runs the chosen mode. `gather` walks a
directory for `.vlt` and `.vlt.md` files.

```voltaic
pub(crate) hash_command : &[String] -> Result () String
hash_command args =
  parsed = parse_hash_args args
  files  = Vec.new!
  it = parsed.inputs.iter!
  loop
    Some input = it.next! else break
    gather input $ &mut files
  files.sort!
  | parsed.normalised = normalised_forms files
  | _                 =
    found = hash_files $ files.as_slice!
    | parsed.emit  = emit $ found.as_slice!
    | parsed.check = check $ found.as_slice!
    | parsed.json  = listing $ found.as_slice!
    | _            = printed $ found.as_slice!

gather : &PathBuf -> &mut Vec PathBuf -> ()
gather input found =
  | not input.is_dir! =
    found.push input.clone!
    ()
  | _                 =
    | std.fs.read_dir input is Ok entries =
      it = entries.flatten!
      loop
        Some entry = it.next! else break
        path = entry.path!
        | path.is_dir! or path.extension!.is_some_and (e -> e == "vlt") or voltaic_driver.is_literate (&path) = gather (&path) found
      ()
    | _                                   = ()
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
  it = found.iter!
  loop
    Some pair = it.next! else break
    file = &pair.0
    (write_sidecar file)?
    shown = sidecar_path file
    print "{(.display shown)}: {(.len (interface_hashes file))} published hash(es)"
  Ok ()

check : &[(PathBuf, Vec DefinitionHash)] -> Result () String
check found =
  stale : Vec String = Vec.new!
  it = found.iter!
  loop
    Some pair = it.next! else break
    file     = &pair.0
    expected = interface_hashes file
    target   = sidecar_path file
    shown    = target.display!.to_string!
    | (std.fs.read_to_string $ &target) is Ok recorded and (voltaic_lattice.read_sidecar $ &recorded).hashes == expected = ()
    | (std.fs.read_to_string $ &target) is Ok _                                                                          = stale.push (format "  {shown}'s hash section disagrees with its source")
    | _                                                                                                                  = stale.push (format "  {shown} is missing")
  | stale.is_empty! =
    print "{(.len found)} file(s): every interface file's hash section is current"
    Ok ()
  | _               =
    listed = stale.join "\n"
    Err $ format "error: stale hash sections:\n{listed}\nrun `voltaic hash --emit` on them\n"

printed : &[(PathBuf, Vec DefinitionHash)] -> Result () String
printed found =
  several = found.len! > 1
  it = found.iter!
  loop
    Some pair = it.next! else break
    file   = &pair.0
    hashes = &pair.1
    shown  = file.display!.to_string!
    | not several =
      std.print "{(hash_sidecar_text (hashes.as_slice!))}"
      ()
    | _           =
      it1 = hashes.iter!
      loop
        Some one = it1.next! else break
        print "{shown}\t{one.name}\t{one.hash}"
  Ok ()

listing : &[(PathBuf, Vec DefinitionHash)] -> Result () String
listing found =
  mut rows = Vec.new!
  it = found.iter!
  loop
    Some pair = it.next! else break
    file   = &pair.0
    hashes = &pair.1
    shown  = file.display!.to_string!
    it1 = hashes.iter!
    loop
      Some one = it1.next! else break
      rows.push (row shown.as_str! one)
  text = (serde_json.to_string_pretty $ &Value.Array rows).map_err (e -> format "error: cannot write the JSON: {e}")
  print "{text}"
  Ok ()

row : &str -> &DefinitionHash -> Value
row file one =
  mut entry = Map.new!
  entry.insert "file".to_string! (Value.String $ file.to_string!)
  entry.insert "name".to_string! (Value.String $ one.name.clone!)
  entry.insert "hash".to_string! (Value.String $ one.hash.clone!)
  Value.Object entry

test "hash refuses an empty argument list"
  parsed = parse_hash_args $ &Vec.new!
  assert $ parsed.is_err!
  assert $ parsed.unwrap_err!.contains "at least one"

test "hash takes its modes one at a time"
  args   = vec "a.vlt".to_string! "--emit".to_string! "--check".to_string!
  parsed = parse_hash_args $ args.as_slice!
  assert $ parsed.is_err!
  assert $ parsed.unwrap_err!.contains "separate modes"

test "hash reads its flags and paths"
  args   = vec "a.vlt".to_string! "--json".to_string! "b.vlt".to_string!
  parsed = (parse_hash_args $ args.as_slice!).expect "should parse"
  assert parsed.json
  assert $ not parsed.emit and not parsed.check
  assert_eq parsed.inputs.len! 2

test "an unknown flag is refused rather than taken as a path"
  args   = vec $ "--nope".to_string!
  parsed = parse_hash_args $ args.as_slice!
  assert parsed.is_err!
  assert $ parsed.unwrap_err!.contains "unknown flag"
```

`normalised_forms` prints each definition's name and its normalised text.

```voltaic
normalised_forms : Vec PathBuf -> Result () String
normalised_forms files =
  it = files.iter!
  loop
    Some file = it.next! else break
    shown = file.display!.to_string!
    raw   = (std.fs.read_to_string file).map_err (e -> format "error: cannot read {shown}: {e}")
    text  = voltaic_driver.voltaic_text file raw
    found = (voltaic_driver.normalise_at file text.as_str!).map_err (e -> format "error: {shown} does not parse: {e}")
    it1 = found.iter!
    loop
      Some one = it1.next! else break
      print "{one.name}\n  {one.text}"
  Ok ()
```
