# `voltaic migrate --simplify`

`simplify_command` deletes the signature lines a file does not need: a signature is
removed when the file without it still builds to the same Rust and is still canonical.
It reports, per file and in total, how many signature lines were deleted and how many are
load-bearing, and a file the compiler cannot read is refused.

```voltaic
import crate.migrate_command.{replace, settled}
```

`Simplified` is one file's result: the new text and the counts. `Head` is the parsed
start of a signature line: its indentation, its visibility and its name.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data Simplified
  pub(crate) text    String
  pub(crate) written usize
  pub(crate) deleted usize

@derive Debug Clone PartialEq Eq
pub(crate) data Head
  pub(crate) pad      String
  pub(crate) exported String
  pub(crate) name     String
```

`simplify_command` rewrites each file and its sidecar, unless `--dry-run`.

```voltaic
pub(crate) simplify_command : &[PathBuf] -> bool -> Result () String
simplify_command files dry_run =
  written = 0
  deleted = 0
  refused : Vec String = Vec.new!
  it = files.iter!
  loop
    Some path = it.next! else break
    shown  = path.display!.to_string!
    source = (std.fs.read_to_string path).map_err (e -> format "error: cannot read {shown}: {e}")
    | simplified path (&source) is Err reason =
      print "{shown}: refused: {reason}"
      refused.push shown
    | simplified path (&source) is Ok result  =
      written += result.written
      deleted += result.deleted
      removed = result.deleted
      held    = result.written - result.deleted
      print "{shown}: {removed} signature lines deleted, {held} load-bearing"
      | not dry_run and result.deleted > 0 =
        (replace path (&result.text))?
        | (crate.sig_command.sidecar_path path).exists! = crate.sig_command.write_sidecar path
  load    = written - deleted
  percent = ((load * 100).checked_div written).unwrap_or 0
  print "{written} signature lines: {deleted} deleted, {load} load-bearing ({percent}%)"
  | dry_run = print "dry run: nothing was written"

  | refused.is_empty! = Ok ()
  | _                 =
    turned_away = refused.len!
    Err $ format "error: not simplified: {turned_away}"
```

`simplified` tries each signature in turn, from the top, and keeps a deletion when
`keeps_the_rust` holds.

```voltaic
pub(crate) simplified : &Path -> &str -> Result Simplified String
simplified path source =
  before  = (voltaic_driver.transpile path source).map_err (problems -> format "the compiler cannot read it: {(.len problems)} diagnostics")
  current = source.to_string!
  written = 0
  deleted = 0
  from    = 0
  loop
    Some at = signature_at current from else break
    written += 1
    candidate = without_signature current at
    from      = at + 1
    | keeps_the_rust path (&before) $ &candidate =
      current = candidate
      deleted += 1
      from = at
  Ok (Simplified text: current written: written deleted: deleted)

keeps_the_rust : &Path -> &str -> &str -> bool
keeps_the_rust path before candidate =
  | voltaic_driver.transpile path candidate is Ok after = (voltaic_driver.compare before (&after)).passed! and settled candidate
  | voltaic_driver.transpile path candidate is Err _    = false
```

`signature_at` finds the next signature line from a line number. `is_signature` accepts
`name : …` at the top level, or inside an instance, when the next line is an equation of
the same name; `signature_parts` reads the head of such a line, and `in_instance` looks
back for the block an indented line sits in. `without_signature` removes the line and
moves its visibility onto the equation below.

```voltaic
pub(crate) signature_at : &str -> usize -> Option usize
signature_at text from =
  lines : Vec (&str) = text.lines!.collect!
  ~(from..lines.len!).find (index -> is_signature lines $ *index)

is_signature : &[&str] -> usize -> bool
is_signature lines index =
  | signature_parts lines[index] is Some head =
    | lines[index].contains "Option<Option<" or not head.pad.is_empty! and not in_instance lines index = false
    | _                                                                                                =
      | lines.get (index + 1) is Some next =
        expect = format "{head.pad}{head.name}"
        | not next.starts_with expect.as_str! = false
        | _                                   =
          rest = &next[expect.len!..next.len!]
          rest.starts_with ' ' and not rest.starts_with " : "
      | _                                  = false
  | _                                         = false

pub(crate) signature_parts : &str -> Option Head
signature_parts line =
  body     = line.trim_start!
  pad      = &line[0..line.len! - body.len!]
  rest     = body
  exported = ""
  it = ["pub(crate) ", "pub(super) ", "pub "].into_iter!
  loop
    Some prefix = it.next! else break
    | rest.starts_with prefix =
      exported = prefix
      rest     = &rest[prefix.len!..rest.len!]
      break
  end = 0
  it = rest.char_indices!
  loop
    Some pair = it.next! else break
    | not (pair.1 == '_' or pair.1.is_alphanumeric!) =
      break
    end = pair.0 + pair.1.len_utf8!
  | end == 0 or not rest[end..rest.len!].starts_with " : " = None
  | _                                                      = Some (Head pad: pad.to_string! exported: exported.to_string! name: rest[0..end].to_string!)

in_instance : &[&str] -> usize -> bool
in_instance lines index = 'done
  it = (0..index).rev!
  loop
    Some back = it.next! else break
    line = lines[back]
    | line.trim!.is_empty! or line.starts_with ' ' or line.starts_with "--" or line.starts_with "#[" or line.starts_with '@' = ()
    | _                                                                                                                      =
      break 'done line.starts_with "instance " or line.starts_with "pub instance "
  false

pub(crate) without_signature : &str -> usize -> String
without_signature text at =
  lines : Vec (&str) = text.lines!.collect!
  | signature_parts lines[at] is Some head =
    out = String.new!
    it = lines.iter!.enumerate!
    loop
      Some pair = it.next! else break
      | pair.0 == at = ()
      | _            =
        line = *pair.1
        | pair.0 == at + 1 and not head.exported.is_empty! =
          out.push_str (&head.pad)
          out.push_str (&head.exported)
          out.push_str (&line[head.pad.len!..line.len!])
          out.push '\n'
          ()
        | _                                                =
          out.push_str line
          out.push '\n'
    out
  | _                                      = text.to_string!
```
