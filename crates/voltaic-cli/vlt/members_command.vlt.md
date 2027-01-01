# `voltaic migrate --members`

`members_command` moves receiver equations written at the top level under the type they
belong to, using the driver's `members` rewrite. A file is rewritten only when the moved
source is a formatter fixpoint, parses, and builds to the same Rust, so a refused move
leaves the file as it was. It reports how many equations moved and, grouped and
counted, why the others stayed.

```voltaic
import crate.migrate_command.{compared, replace, settled}

pub(crate) members_command : &[PathBuf] -> bool -> Result () String
members_command files dry_run =
  moved = 0
  changed = 0
  reasons : Vec String = Vec.new!
  it = files.iter!
  loop
    Some path = it.next! else break
    shown  = path.display!.to_string!
    source = (std.fs.read_to_string path).map_err (e -> format "error: cannot read {shown}: {e}")
    | members_one path (&source) dry_run is Ok result  =
      moved += result.0
      | result.0 > 0 =
        changed += 1
      reasons.extend result.1
    | members_one path (&source) dry_run is Err reason =
      print "{shown}: refused: {reason}"
      reasons.push $ format "file refused: {reason}"
  reasons.sort!
  print "{moved} receiver equations moved under their type in {changed} files"
  at = 0
  loop
    Some reason = reasons.get at else break
    mut run = 0
    loop
      Some other = reasons.get (at + run) else break
      | other != reason =
        break
      run += 1
    print "kept: {reason}: {run}"
    at += run
  | dry_run = print "dry run: nothing was written"
  Ok ()
```

`members_one` migrates one file. When moving every candidate at once passes the gate it
does that; otherwise it tries each name's equations as a group, keeps the groups that
pass, and records a reason for the rest. A file that is not already canonical is refused
before anything moves.

```voltaic
members_one : &PathBuf -> &str -> bool -> Result (usize, Vec String) String
members_one path source dry_run =
  program = (voltaic_parser.parse_source_accepting_self source).map_err (_ -> String.from "does not parse")
  all     = voltaic_driver.members $ &program
  | all.moved == 0     = Ok (0, all.kept)
  | not settled source = Err $ String.from "not a formatter fixpoint before the move"
  | _                  =
    extra : Vec String  = Vec.new!
    allowed : Vec usize = Vec.new!
    | gated path source (&all) is Ok _ = allowed.extend $ all.indices.clone!
    | _                                =
      done : Vec String = Vec.new!
      at = 0
      loop
        Some name = all.names.get at else break
        at += 1
        | done.contains name = ()
        | _                  =
          done.push $ name.clone!
          mut group : Vec usize = Vec.new!
          mut nth = 0
          loop
            Some other = all.names.get nth else break
            | other == name = group.push $ all.indices[nth]
            nth += 1
          mut trial = allowed.clone!
          trial.extend $ group.clone!
          attempt = voltaic_driver.members_among (&program) true (&trial)
          | gated path source (&attempt) is Ok _    = allowed.extend $ group.clone!
          | gated path source (&attempt) is Err why =
            mut each = 0
            loop
              | each >= group.len! =
                break
              extra.push $ format "moving it is refused: {why}"
              each += 1

    | allowed.is_empty! =
      mut left = all.kept.clone!
      left.extend extra
      Ok (0, left)
    | _                 =
      found    = voltaic_driver.members_among (&program) true (&allowed)
      migrated = gated path source $ &found
      | not dry_run =
        (replace path (&migrated))?
        | (crate.sig_command.sidecar_path path).exists! = crate.sig_command.write_sidecar path
      left = all.kept.clone!
      left.extend extra
      Ok (found.moved, left)
```

`gated` formats the rewritten program and checks it is canonical, parses, and keeps the
generated Rust. `members_compared` treats two outputs as the same when they hold the same
items outside `impl` blocks and the same members inside them, in any order, since moving
an equation can reorder an `impl`; otherwise it falls back to the migrator's own
comparison. `impl_set` splits generated Rust that way.

```voltaic
gated : &std.path.Path -> &str -> &voltaic_driver.Moved -> Result String String
gated path source found =
  migrated = voltaic_fmt.format (&found.program) source
  | not settled (&migrated)                                          = Err $ String.from "the rewritten source is not a formatter fixpoint"
  | (voltaic_parser.parse_source_accepting_self $ &migrated).is_err! = Err $ String.from "the rewritten source does not parse"
  | _                                                                =
    note = members_compared path source $ &migrated
    | note.is_some! = Err $ String.from "the generated Rust differs"
    | _             = Ok migrated

pub(crate) members_compared : &std.path.Path -> &str -> &str -> Result (Option String) String
members_compared path original migrated =
  | voltaic_driver.transpile path original is Ok before =
    | voltaic_driver.transpile path migrated is Ok after =
      | impl_set (&before) == impl_set (&after) = Ok None
      | _                                       = ~compared path original migrated
    | _                                                  = Ok $ Some $ String.from "the rewritten source does not compile"
  | _                                                   = Ok $ Some $ String.from "the original does not compile"

impl_set : &str -> (Vec String, Vec String)
impl_set text =
  outside : Vec String = Vec.new!
  items : Vec String = Vec.new!
  header = String.new!
  inside = false
  pad : usize = 0
  lead = String.new!
  current = String.new!
  it = text.lines!
  loop
    Some line = it.next! else break
    trimmed = line.trim_start!
    indent  = line.len! - trimmed.len!
    | line.trim!.is_empty!                                                                         = ()
    | not inside and (line.starts_with "impl " or line.starts_with "impl<") and line.ends_with '{' =
      header  = line.to_string!
      inside  = true
      pad     = 0
      lead    = String.new!
      current = String.new!
    | not inside                                                                                   = outside.push $ line.to_string!
    | line == "}}"                                                                                 =
      | not current.is_empty! = items.push $ format "{header}\n{current}"
      inside = false
    | _                                                                                            =
      | pad == 0 =
        pad = indent
      level = indent == pad
      | level and (trimmed.starts_with "//" or trimmed.starts_with "#[") =
        lead.push_str line
        lead.push '\n'
      | level and not trimmed.starts_with "}}"                           =
        | not current.is_empty! = items.push $ format "{header}\n{current}"
        current = lead.clone!
        current.push_str line
        current.push '\n'
        lead = String.new!
      | _                                                                =
        current.push_str line
        current.push '\n'
  items.sort!
  (outside, items)
```
