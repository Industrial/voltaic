# Putting the rest of a loop body under its guard, in place of `continue`

[#526](<../../../../docs/141 - Names, Records and Declarations.md#71-continue-culled-q19>)
takes `continue` out of Voltaic 4: a loop body that skips the rest of an iteration is
written with the rest **under** the condition that lets it run. This rewrite does that for
the two shapes that are 96% of the compiler's sites (doc 141 §7.1):

- **A**, a pattern binding that falls back to `continue`, directly in the loop body:
  `Some s = e else continue` and the rest becomes the ladder row `| e is Some s =` with the
  rest indented under it;
- **B**, a ladder directly in the loop body whose every row ends in an exit and at least one
  row in `continue`: each such `continue` becomes `()`, and the rest becomes the ladder's
  `| _ =` row. An arm whose whole body is `continue`, `| c = continue`, is the same shape
  (doc 141's B′), so it is written `| c = ()` with the rest under `| _ =`, which needs no `not`.

A `continue` nested deeper than that (doc 141's shape C), a binding with `mut` or a type, a
multi-line pattern, a labelled `continue`, and a ladder that already has a `| _ =` row or a
row that falls through are left as they are, for a hand edit. The emitted Rust is not the
same (`let … else { continue }` becomes `if let`), so the gate is `Tests`: the file must
still build here, and the crate's tests must be unchanged in count and result at the
crossing ([doc 138 §3.5](<../../../../docs/138 - Voltaic 4 Plan of Plans.md#35-phase-3--the-turn-4-has-the-reasoning>)).
It must run **after #511's shadow rename**, since moving the rest one scope deeper would
turn a shadowing `x = v` in it into a mutation of the outer `x`.

`CONTINUE_GUARD` is the registry's entry and `continue_rewrite` its run: it tries the last
site in the file first and then each one above it, so a site's rest is restructured before the site
above it moves it.

```voltaic
import std::path::Path

import crate::migrate4::page::{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub const CONTINUE_GUARD : Rewrite = Rewrite {
  name = "continue",
  ticket = 526,
  reads = Reads::Syntax,
  gate = GateShape::Tests,
  admits = &[],
  run = continue_rewrite,
}

continue_rewrite : &Path -> &str -> Result Rewritten Refusal
continue_rewrite _path text =
  mut lines : Vec String = ((text.split '\n').map (\line -> line.to_string ())).collect ()
  mut cursor             = lines.len ()
  loop
    Some site = last_site (lines.as_slice ()) cursor else break
    _changed = rewritten_site (&mut lines) site
    cursor := site
  Ok (Rewritten {
    text = lines.join "\n",
    renames = Vec::new (),
    dropped = Vec::new (),
  })

last_site : &[String] -> usize -> Option usize
last_site lines before =
  mut at = before
  loop
    | at == 0 =
      return None
    at -= 1
    | names_continue $ &lines[at] =
      return Some at

names_continue : &str -> bool
names_continue line =
  trimmed = line.trim ()
  !trimmed.starts_with "--" && (trimmed == "continue" || trimmed.ends_with " continue")
```

`rewritten_site` applies the shape the line has, if any, and says whether it changed the
lines. `loop_body_indent` is the indentation of the loop body a line sits directly in, read
by walking up to the first shallower line and asking that it opens a loop: `None` for a
line nested deeper. `rest_of` is the lines after `from` that belong to the same body: until
the first line, not blank, shallower than it, with trailing blank lines left where they are.

```voltaic
rewritten_site : &mut Vec String -> usize -> bool
rewritten_site lines at =
  line    = lines[at].clone ()
  trimmed = line.trim ()
  | trimmed.starts_with '|' || trimmed == "continue" =
    return ladder_site lines at
  guard_site lines at

loop_body_indent : &[String] -> usize -> Option usize
loop_body_indent lines at =
  depth = guard_indent_of $ &lines[at]
  mut i = at
  loop
    | i == 0 =
      return None
    i -= 1
    above = lines[i].trim ()
    | above.is_empty () || above.starts_with "--" || guard_indent_of (&lines[i]) >= depth =
      continue
    opens = above == "loop" || above.ends_with " loop" || above.starts_with "for "
    | opens = return Some depth
    | _     = return None

rest_of : &[String] -> usize -> usize -> (usize, usize)
rest_of lines from depth =
  mut end = from
  mut i   = from
  loop
    | i >= lines.len ()                   =
      break
    | lines[i].trim ().is_empty ()        =
      i += 1
      continue
    | guard_indent_of (&lines[i]) < depth =
      break
    i += 1
    end := i
  (from, end)

guard_indent_of : &str -> usize
guard_indent_of line = line.len () - line.trim_start ().len ()

deeper : &[String] -> usize -> Vec String
deeper lines by =
  pad = " ".repeat by
  (lines.iter ().map (\line -> deepened line $ &pad)).collect ()

deepened : &String -> &str -> String
deepened line pad =
  | line.trim ().is_empty () = line.clone ()
  | _                        = format! \-> "{pad}{line}"
```

Shape A. `guard_binding` splits `pat = e else continue` at its first `=` outside brackets,
and declines a pattern with `mut` or a type, an unbalanced one (a multi-line pattern's last
line), and a labelled `continue`. The guard line becomes the row, and the rest moves two
columns in under it; with no rest the row's body is `()`. `tested` brackets a value holding an
operator looser than `is` (`$`, `||`, `&&`, `??`), which would otherwise take the pattern
test as its operand.

```voltaic
guard_site : &mut Vec String -> usize -> bool
guard_site lines at =
  Some depth = loop_body_indent (lines.as_slice ()) at else return false
  Some parts = guard_binding $ lines[at].trim () else return false
  pad = " ".repeat depth
  span = rest_of (lines.as_slice ()) (at + 1) depth
  moved = deeper (&lines[span.0..span.1]) 2
  scrutinee = tested $ &parts.1
  mut replaced : Vec String = [format! \-> "{pad}| {scrutinee} is {parts.0} ="].to_vec ()
  | moved.is_empty () = replaced.push (format! \-> "{pad}  ()")
  replaced.extend moved
  tail = lines.split_off span.1
  lines.truncate at
  lines.extend replaced
  lines.extend tail
  true

guard_binding : &str -> Option (String, String)
guard_binding line =
  head    = (line.strip_suffix " else continue")?
  eq      = (top_level_equals head)?
  pattern = head[0..eq].trim ()
  value   = head[eq + 1..head.len ()].trim ()
  | pattern.is_empty () || value.is_empty () || pattern.starts_with "mut " || pattern.contains " : " || !balanced pattern =
    return None
  Some (pattern.to_string (), value.to_string ())

top_level_equals : &str -> Option usize
top_level_equals text =
  chars : Vec (usize, char) = text.char_indices ().collect ()
  mut depth : i64 = 0
  mut quoted = false
  mut i = 0
  loop
    | i >= chars.len () =
      return None
    c     = chars[i].1
    prior = (i.checked_sub 1).map (\j -> chars[j].1)
    next  = (chars.get (i + 1)).map (\pair -> pair.1)
    | quoted                                                          = quoted := c != '"' || prior == Some '\\'
    | c == '"'                                                        = quoted := true
    | opens_bracket c                                                 = depth += 1
    | closes_bracket c                                                = depth -= 1
    | c == '=' && depth == 0 && prior == Some ' ' && next == Some ' ' =
      return Some chars[i].0
    | _                                                               = ()
    i += 1

balanced : &str -> bool
balanced text =
  opened = (text.chars ().filter (\c -> opens_bracket $ *c)).count ()
  closed = (text.chars ().filter (\c -> closes_bracket $ *c)).count ()
  opened == closed

tested : &str -> String
tested value =
  | LOOSER_THAN_IS.iter ().any (\op -> value.contains (*op)) = format! \-> "({value})"
  | _                                                        = value.to_string ()

const LOOSER_THAN_IS : [&str; 4] = [" $ ", " || ", " && ", " ?? "]

opens_bracket : char -> bool
opens_bracket c = c == '(' || c == '[' || c == '{'

closes_bracket : char -> bool
closes_bracket c = c == ')' || c == ']' || c == '}'
```

Shape B. `ladder_site` finds the ladder the `continue` ends a row of: the row line itself
for `| c = continue`, otherwise the nearest row above at a shallower indentation, which
must sit directly in the loop body with `continue` its row's last line. `ladder_rows`
collects the ladder's rows, the lines starting `|` at that indentation with their bodies
under them, up to a blank line before a row, which starts a new ladder. Every row must end
in an exit, since a row that falls through would also run the rest, and none may be a
`| _ =` already. Each `continue` becomes `()`, and the rest, without the blank lines that
led it, becomes a `| _ =` row.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data Row
  pub head usize
  pub last usize

ladder_site : &mut Vec String -> usize -> bool
ladder_site lines at =
  Some head = row_of (lines.as_slice ()) at else return false
  Some depth = loop_body_indent (lines.as_slice ()) head else return false
  rows = ladder_rows (lines.as_slice ()) head depth
  | rows.is_empty () || rows.iter ().any (\row -> !ends_in_exit (lines.as_slice ()) row || catches_all (&lines[row.head])) =
    return false
  last = rows[rows.len () - 1].last
  span = rest_of (lines.as_slice ()) (last + 1) depth
  pad  = " ".repeat depth
  mut it = rows.iter ()
  loop
    Some row = it.next () else break
    lines[row.last] := unit_for $ &lines[row.last]
  | span.0 == span.1 =
    return true
  start = (next_code (lines.as_slice ()) span.0).min span.1
  moved = deeper (&lines[start..span.1]) 2
  mut replaced : Vec String = [format! \-> "{pad}| _ ="].to_vec ()
  replaced.extend moved
  tail = lines.split_off span.1
  lines.truncate span.0
  lines.extend replaced
  lines.extend tail
  true

row_of : &[String] -> usize -> Option usize
row_of lines at =
  | lines[at].trim ().starts_with '|' =
    return Some at
  depth = guard_indent_of $ &lines[at]
  mut i = at
  loop
    | i == 0 =
      return None
    i -= 1
    above = lines[i].trim ()
    | above.is_empty () || above.starts_with "--" || guard_indent_of (&lines[i]) >= depth =
      continue
    | above.starts_with '|' && above.ends_with " ="                                       = return Some i
    | _                                                                                   = return None

ladder_rows : &[String] -> usize -> usize -> Vec Row
ladder_rows lines head depth =
  mut first = head
  mut i     = head
  loop
    | i == 0 =
      break
    i -= 1
    above = lines[i].as_str ()
    | above.trim ().is_empty () && is_row (&lines[next_code lines i]) depth =
      break

    | above.trim ().is_empty () || guard_indent_of above > depth =
      continue
    | is_row above depth                                         =
      first := i
      continue
    break
  mut rows : Vec Row = Vec::new ()
  mut at             = first
  loop
    | at >= lines.len () || !(is_row (&lines[at]) depth) =
      break
    span = rest_of lines (at + 1) (depth + 1)
    last =
      | span.1 > span.0 = span.1 - 1
      | _               = at
    rows.push (Row {
      head = at,
      last,
    })
    at := last + 1
  rows

is_row : &str -> usize -> bool
is_row line depth = guard_indent_of line == depth && line.trim ().starts_with '|'

next_code : &[String] -> usize -> usize
next_code lines from =
  mut at = from
  loop
    | at >= lines.len () || !lines[at].trim ().is_empty () =
      return at
    at += 1

ends_in_exit : &[String] -> &Row -> bool
ends_in_exit lines row =
  line = lines[row.last].trim ()
  word =
    | row.last == row.head = (line.rsplit " = ").next ().unwrap_or ""
    | _                    = line
  word == "continue" || word == "break" || word.starts_with "return" || word.starts_with "break "

catches_all : &str -> bool
catches_all head =
  trimmed = head.trim ()
  trimmed.starts_with "| _ =" || trimmed.starts_with "| otherwise ="

unit_for : &str -> String
unit_for line =
  | line.trim () == "continue"               = line.replacen "continue" "()" 1
  | line.trim_end ().ends_with " = continue" =
    cut = line.trim_end ().len () - "continue".len ()
    format! \-> "{(&line[0..cut])}()"
  | _                                        = line.to_string ()
```
