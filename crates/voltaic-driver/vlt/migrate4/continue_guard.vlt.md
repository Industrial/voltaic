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

- **The tail**, a `continue` that is the last thing an iteration runs: the last line of a
  row of a ladder that is the last statement of the loop body, or of a row of a ladder in such
  a row, at any depth. Nothing follows it in the iteration, so it is written `()`, as
  `return_tail` writes a tail `return v` as `v`. This is most of the shape C sites the two
  shapes above leave: a ladder whose other rows fall through, or whose `| _ =` row is the
  rest of the body already.

A `continue` with more of the iteration after it and nested deeper than the loop body
(doc 141's shape C), a binding with `mut` or a type, a multi-line pattern and a labelled
`continue` are left as they are, for a hand edit. The emitted Rust is not the
same (`let … else { continue }` becomes `if let`), so the gate is `Tests`: the file must
still build here, and the crate's tests must be unchanged in count and result at the
crossing ([doc 138 §3.5](<../../../../docs/138 - Voltaic 4 Plan of Plans.md#35-phase-3--the-turn-4-has-the-reasoning>)).
It must run **after #511's shadow rename**, since moving the rest one scope deeper would
turn a shadowing `x = v` in it into a mutation of the outer `x`.

Two things about the new row are load-bearing, and both were found by crossing
`voltaic-driver` (#710). The rest ends a row now, so its last value is the row's: a call
whose value is not `()`, `map.insert k v`, would sit beside rows whose value is `()`, and a
pattern row's `match` then has arms of two types. Unless the rest already ends in an exit, a
`()`, an assignment, or a ladder whose value is `()` (one with no `| _ =` row, which is an
`if` with no `else`, or one whose every row ends so), a `()` is written after it
(`ends_in_unit`). And a row written on the
line after a ladder's last row joins that ladder, which makes it an `else` that is skipped
whenever an earlier row runs; the guard was a statement of its own, so shape A's row is put
after a blank line when it follows a ladder (`follows_ladder`), which keeps it one.

`CONTINUE_GUARD` is the registry's entry and `continue_rewrite` its run: it tries the last
site in the file first and then each one above it, so a site's rest is restructured before the site
above it moves it. Every `continue` still in the file afterwards is reported as `manual` with
its line (`sites_left`), so a run that leaves sites says so instead of reporting nothing
(#710). An edit that would add a binding the 4.0 reading takes for an assignment
([`shadow_rename`](shadow_rename.vlt.md)'s `assigning_bindings`) is undone and its site reported apart,
since the shadow rename no longer renames a rebinding that 4.0 already reads as an
assignment (#775).

```voltaic
import std.path.Path

import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub CONTINUE_GUARD : Rewrite = Rewrite
  name: "continue"
  ticket: 526
  reads: Reads.Syntax
  gate: GateShape.Tests
  admits: &[]
  run: continue_rewrite

continue_rewrite : &Path -> &str -> Result Rewritten Refusal
continue_rewrite _path text =
  lines : Vec String = ((text.split '\n').map (line -> line.to_string!)).collect!
  held : Vec String  = Vec.new!
  cursor             = lines.len!
  loop
    Some site = last_site lines.as_slice! cursor else break
    kept    = lines.clone!
    changed = rewritten_site lines site
    | changed and crate.migrate4.shadow_rename.assigning_bindings (&lines.join "\n") > crate.migrate4.shadow_rename.assigning_bindings (&kept.join "\n") =
      held.push (kept[site].trim!.to_string!)
      lines = kept
    cursor = site
  left = sites_left held.as_slice! lines.as_slice!
  Ok (Rewritten text: (lines.join "\n") renames: Vec.new! dropped: Vec.new! manual: left)

sites_left : &[String] -> &[String] -> Vec Refusal
sites_left held lines = 'done
  left : Vec Refusal = Vec.new!
  at = 0
  loop
    | at >= lines.len!                                                                 =
      break 'done left
    | names_continue (&lines[at]) and held.iter!.any (line -> line == lines[at].trim!) = left.push (Refusal line: (Some $ at + 1) reason: (String.from REBINDS))
    | names_continue $ &lines[at]                                                      = left.push (Refusal line: (Some $ at + 1) reason: (String.from LEFT))
    | _                                                                                = ()
    at += 1

LEFT : &str
LEFT = "manual: a `continue` this rewrite has no shape for, nested deeper than the loop body or after a row that falls through (doc 141 §7.1): put the rest of the loop body under the condition that lets it run, by hand"

REBINDS : &str
REBINDS = "manual: moving the rest of the loop body under a row would turn a rebinding in it into an assignment to the outer name, which 4.0 reads an inner-scope `=` as (#511, #775): rename the rebinding, then rewrite the `continue` by hand"

last_site : &[String] -> usize -> Option usize
last_site lines before = 'done
  at = before
  loop
    | at == 0 =
      break 'done None
    at -= 1
    | names_continue $ &lines[at] =
      break 'done Some at

names_continue : &str -> bool
names_continue line =
  trimmed = line.trim!
  not trimmed.starts_with "--" and (trimmed == "continue" or trimmed.ends_with " continue")
```

`rewritten_site` applies the shape the line has, if any, and says whether it changed the
lines. `loop_body_indent` is the indentation of the loop body a line sits directly in, read
by walking up to the first shallower line and asking that it opens a loop: `None` for a
line nested deeper. `rest_of` is the lines after `from` that belong to the same body: until
the first line, not blank, shallower than it, with trailing blank lines left where they are.

```voltaic
rewritten_site : &mut Vec String -> usize -> bool
rewritten_site lines at =
  line    = lines[at].clone!
  trimmed = line.trim!
  | trimmed.starts_with '|' or trimmed == "continue" = ladder_site lines at or tail_site lines at
  | _                                                = guard_site lines at

loop_body_indent : &[String] -> usize -> Option usize
loop_body_indent lines at = 'done
  depth = guard_indent_of $ &lines[at]
  i     = at
  loop
    | i == 0 =
      break 'done None
    i -= 1
    above = lines[i].trim!
    | above.is_empty! or above.starts_with "--" or guard_indent_of (&lines[i]) >= depth = ()
    | _                                                                                 =
      opens = above == "loop" or above.ends_with " loop" or above.starts_with "for "
      | opens = break 'done Some depth
      | _     = break 'done None

rest_of : &[String] -> usize -> usize -> (usize, usize)
rest_of lines from depth =
  end = from
  i   = from
  loop
    | i >= lines.len!                     =
      break
    | lines[i].trim!.is_empty!            =
      i += 1
      ()
    | guard_indent_of (&lines[i]) < depth =
      break
    | _                                   =
      i += 1
      end = i
  (from, end)

guard_indent_of : &str -> usize
guard_indent_of line = line.len! - line.trim_start!.len!

deeper : &[String] -> usize -> Vec String
deeper lines by =
  pad = " ".repeat by
  (lines.iter!.map (line -> deepened line $ &pad)).collect!

deepened : &String -> &str -> String
deepened line pad =
  | line.trim!.is_empty! = line.clone!
  | _                    = format "{pad}{line}"
```

The tail. `tail_site` writes a tail `continue` as `()`. `in_tail` walks up from it: each
line on the way must end its block (`ends_its_block`), a row's block being its ladder, so
only sibling rows may follow it; the line above that opens the block must be a row, whose
ladder is then checked the same way, until it is the `loop` itself; each step climbs at least one line, so the walk takes no
more steps than the page has lines. A blank line before a row starts a new ladder, which is
more of the block.

```voltaic
tail_site : &mut Vec String -> usize -> bool
tail_site lines at =
  written = unit_for $ &lines[at]
  | written == lines[at] or not in_tail lines.as_slice! at = false
  | _                                                      =
    lines[at] = written
    true

in_tail : &[String] -> usize -> bool
in_tail lines at = 'done
  pos = at
  climb = (0..lines.len!).into_iter!
  loop
    Some _ = climb.next! else break
    | not ends_its_block lines pos =
      break 'done false
    Some up = opener_of lines pos else break 'done false
    above = lines[up].trim!
    | above == "loop" or above.ends_with " loop"           =
      break 'done true
    | not (above.starts_with '|' and above.ends_with " =") =
      break 'done false
    pos = up
  false

ends_its_block : &[String] -> usize -> bool
ends_its_block lines pos = 'done
  depth = guard_indent_of $ &lines[pos]
  row   = lines[pos].trim!.starts_with '|'
  blank = false
  rest = lines.iter!.skip (pos + 1)
  loop
    Some next = rest.next! else break
    line    = next.as_str!
    trimmed = line.trim!
    | trimmed.is_empty!                                        =
      blank = true
    | trimmed.starts_with "--" or guard_indent_of line > depth = ()
    | guard_indent_of line < depth                             =
      break 'done true
    | row and not blank and trimmed.starts_with '|'            = ()
    | _                                                        =
      break 'done false
  true

opener_of : &[String] -> usize -> Option usize
opener_of lines pos = 'done
  depth = guard_indent_of $ &lines[pos]
  up = (0..pos).rev!
  loop
    Some i = up.next! else break
    above = lines[i].trim!
    | not (above.is_empty! or above.starts_with "--" or guard_indent_of (&lines[i]) >= depth) =
      break 'done Some i
  None
```

Shape A. `guard_binding` splits `pat = e else continue` at its first `=` outside brackets,
and declines a pattern with `mut` or a type, an unbalanced one (a multi-line pattern's last
line), and a labelled `continue`. The guard line becomes the row, and the rest moves two
columns in under it; with no rest the row's body is `()`. `tested` brackets a value holding an
operator looser than `is` (`$`, `||`, `&&`, `or`, `and`, `??`), which would otherwise take the
pattern test as its operand.

Two guards in a row would become two nested rows, which emit two nested `if let`s with no
`else`, and clippy's `collapsible_if` refuses that (#706). So when the rest is exactly one row
with no `| _ =` and nothing after it, as the guard below leaves it, the two conditions are
joined with `and` into one row, which emits one let chain (`joined_guard`). A condition with
`or`, `||`, `$` or `??` in it is not joined, since a pattern test cannot be bracketed inside
a chain.

```voltaic
guard_site : &mut Vec String -> usize -> bool
guard_site lines at =
  | loop_body_indent lines.as_slice! at is Some depth =
    | (guard_binding $ lines[at].trim!) is Some parts =
      pad = " ".repeat depth
      span = rest_of lines.as_slice! (at + 1) depth
      moved = deeper (&lines[span.0..span.1]) 2
      scrutinee = tested $ &parts.1
      replaced : Vec String = Vec.new!
      | follows_ladder lines.as_slice! at depth = replaced.push String.new!

      | joined_guard moved.as_slice! (depth + 2) is Some inner =
        replaced.push (format "{pad}| {scrutinee} is {parts.0} and {inner} =")
        replaced.extend (shallower (&moved[1..moved.len!]) 2)
      | _                                                      =
        replaced.push (format "{pad}| {scrutinee} is {parts.0} =")
        replaced.extend moved

      | not ends_in_unit replaced.as_slice! (depth + 2) = replaced.push (format "{pad}  ()")
      tail = lines.split_off span.1
      lines.truncate at
      lines.extend replaced
      lines.extend tail
      true
    | _                                               = false
  | _                                                 = false

joined_guard : &[String] -> usize -> Option String
joined_guard moved base =
  | moved.is_empty! = None
  | _               =
    first       = &moved[0]
    head        = first.trim!
    rest_deeper = moved[1..moved.len!].iter!.all (line -> line.trim!.is_empty! or guard_indent_of line > base)
    | guard_indent_of first != base or not head.starts_with '|' or not head.ends_with " =" or catches_all head or not rest_deeper = None
    | _                                                                                                                           =
      inner = head[1..head.len! - 2].trim!
      | inner.is_empty! or SPLITS_A_CHAIN.iter!.any (op -> inner.contains (*op)) = None
      | _                                                                        = Some inner.to_string!

SPLITS_A_CHAIN : [&str; 4] = [" or ", " || ", " $ ", " ?? "]

shallower : &[String] -> usize -> Vec String
shallower lines by = (lines.iter!.map (line -> line[(by.min $ guard_indent_of line)..line.len!].to_string!)).collect!

guard_binding : &str -> Option (String, String)
guard_binding line =
  head    = line.strip_suffix " else continue"
  eq      = top_level_equals head
  pattern = head[0..eq].trim!
  value   = head[eq + 1..head.len!].trim!
  | pattern.is_empty! or value.is_empty! or pattern.starts_with "mut " or pattern.contains " : " or not balanced pattern = None
  | _                                                                                                                    = Some (pattern.to_string!, value.to_string!)

top_level_equals : &str -> Option usize
top_level_equals text = 'done
  chars : Vec (usize, char) = text.char_indices!.collect!
  depth : i64 = 0
  quoted = false
  i = 0
  loop
    | i >= chars.len! =
      break 'done None
    c     = chars[i].1
    prior = (i.checked_sub 1).map (j -> chars[j].1)
    next  = (chars.get (i + 1)).map (pair -> pair.1)
    | quoted                                                             =
      quoted = c != '"' or prior == Some '\\'
    | c == '"'                                                           =
      quoted = true
    | opens_bracket c                                                    = depth += 1
    | closes_bracket c                                                   = depth -= 1
    | c == '=' and depth == 0 and prior == Some ' ' and next == Some ' ' =
      break 'done Some chars[i].0
    | _                                                                  = ()
    i += 1

follows_ladder : &[String] -> usize -> usize -> bool
follows_ladder lines at depth = 'done
  i = at
  loop
    | i == 0 =
      break 'done false
    i -= 1
    above = lines[i].as_str!
    | above.trim!.is_empty!         = break 'done false
    | guard_indent_of above > depth = ()
    | _                             =
      break 'done guard_indent_of above == depth and above.trim!.starts_with '|'

ends_in_unit : &[String] -> usize -> bool
ends_in_unit lines base =
  | lines.iter!.rposition (line -> not line.trim!.is_empty!) is Some end =
    line = lines[end].as_str!
    | guard_indent_of line < base                                     = false
    | guard_indent_of line == base and not line.trim!.starts_with '|' = unit_value line.trim!
    | _                                                               =
      heads = trailing_rows lines end base
      | heads.is_empty!                                           = false
      | not heads.iter!.any (head -> catches_all $ &lines[*head]) = true
      | _                                                         = (0..heads.len!).all (k -> row_is_unit $ &lines[heads[k]..(heads.get (k + 1)).copied!.unwrap_or (end + 1)])
  | _                                                                    = false

trailing_rows : &[String] -> usize -> usize -> Vec usize
trailing_rows lines end base =
  heads : Vec usize = Vec.new!
  i = end
  loop
    line = lines[i].as_str!
    | line.trim!.is_empty! and is_row (&lines[next_code lines i]) base =
      break
    | line.trim!.is_empty! or guard_indent_of line > base              = ()
    | is_row line base                                                 =
      heads.push i
      ()
    | _                                                                =
      break

    | i == 0 =
      break
    i -= 1
  heads.reverse!
  heads

row_is_unit : &[String] -> bool
row_is_unit row =
  | row.iter!.rposition (line -> not line.trim!.is_empty!) is Some end =
    | end == 0 = unit_value $ (row[0].trim!.rsplit " = ").next!.unwrap_or ""
    | _        =
      start = next_code row 1
      ends_in_unit (&row[start..end + 1]) $ guard_indent_of $ &row[start]
  | _                                                                  = false

unit_value : &str -> bool
unit_value value = value == "()" or value == "continue" or value == "break" or value.ends_with " continue" or value.starts_with "break " or value.starts_with "return" or UNIT_ASSIGNMENTS.iter!.any (op -> value.contains (*op))

UNIT_ASSIGNMENTS : [&str; 11] = [" := ", " += ", " -= ", " *= ", " /= ", " %= ", " |= ", " &= ", " ^= ", " <<= ", " >>= "]

balanced : &str -> bool
balanced text =
  opened = (text.chars!.filter (c -> opens_bracket $ *c)).count!
  closed = (text.chars!.filter (c -> closes_bracket $ *c)).count!
  opened == closed

tested : &str -> String
tested value =
  | LOOSER_THAN_IS.iter!.any (op -> value.contains (*op)) = format "({value})"
  | _                                                     = value.to_string!

LOOSER_THAN_IS : [&str; 6] = [" $ ", " || ", " && ", " or ", " and ", " ?? "]

opens_bracket : char -> bool
opens_bracket c = c == '(' or c == '[' or c == '{'

closes_bracket : char -> bool
closes_bracket c = c == ')' or c == ']' or c == '}'
```

Shape B. `ladder_site` finds the ladder the `continue` ends a row of: the row line itself
for `| c = continue`, otherwise the nearest row above at a shallower indentation, which
must sit directly in the loop body with `continue` its row's last line. `ladder_rows`
collects the ladder's rows, the lines starting `|` at that indentation with their bodies
under them, up to a blank line before a row, which starts a new ladder. Every row must end
in an exit, since a row that falls through would also run the rest, and none may be a
`| _ =` already. Each `continue` becomes `()`, and the rest, without the blank lines that
led it, becomes a `| _ =` row.

Two rows in a row whose whole body is now `()` emit `if a { (); } else if b { (); }`, which
clippy's `if_same_then_else` refuses (#706), so each run of them is joined into one row,
`| a or b = ()` (`merged_rows`). A row with a pattern test is never joined, since its
bindings cannot cross an `or`.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data Row
  pub head usize
  pub last usize

ladder_site : &mut Vec String -> usize -> bool
ladder_site lines at =
  | row_of lines.as_slice! at is Some head =
    | loop_body_indent lines.as_slice! head is Some depth =
      rows = ladder_rows lines.as_slice! head depth
      | rows.is_empty! or rows.iter!.any (row -> not ends_in_exit lines.as_slice! row or catches_all (&lines[row.head])) = false
      | _                                                                                                                =
        first = rows[0].head
        last  = rows[rows.len! - 1].last
        span  = rest_of lines.as_slice! (last + 1) depth
        pad   = " ".repeat depth
        it = rows.iter!
        loop
          Some row = it.next! else break
          lines[row.last] = unit_for $ &lines[row.last]
        | span.0 != span.1 =
          start = (next_code lines.as_slice! span.0).min span.1
          moved = deeper (&lines[start..span.1]) 2
          replaced : Vec String = [format "{pad}| _ ="].to_vec!
          replaced.extend moved
          | not ends_in_unit replaced.as_slice! (depth + 2) = replaced.push (format "{pad}  ()")
          tail = lines.split_off span.1
          lines.truncate span.0
          lines.extend replaced
          lines.extend tail

        merged = merged_rows lines.as_slice! rows.as_slice! $ &pad
        after = lines.split_off $ last + 1
        lines.truncate first
        lines.extend merged
        lines.extend after
        true
    | _                                                   = false
  | _                                      = false

merged_rows : &[String] -> &[Row] -> &str -> Vec String
merged_rows lines rows pad =
  out : Vec String = Vec.new!
  run : Vec Row    = Vec.new!
  it = rows.iter!
  loop
    Some row = it.next! else break
    | skip_condition lines row is Some _ =
      run.push (*row)
      ()
    | _                                  =
      flushed lines run out pad
      out.extend (lines[row.head..row.last + 1].iter!.cloned!)
  flushed lines run out pad
  out

flushed : &[String] -> &mut Vec Row -> &mut Vec String -> &str -> ()
flushed lines run out pad =
  | run.len! == 1 = out.extend (lines[run[0].head..run[0].last + 1].iter!.cloned!)
  | run.len! > 1  =
    conditions : Vec String = (run.iter!.filter_map (row -> skip_condition lines row)).collect!
    joined = conditions.join " or "
    out.push (format "{pad}| {joined} = ()")

  run.clear!

skip_condition : &[String] -> &Row -> Option String
skip_condition lines row =
  head = lines[row.head].trim!
  condition =
    | row.head == row.last and head.ends_with "= ()"                                     = head[1..head.len! - 4].trim!
    | row.last == row.head + 1 and head.ends_with " =" and lines[row.last].trim! == "()" = head[1..head.len! - 2].trim!
    | _                                                                                  = ""
  | condition.is_empty! or condition.contains " is " or catches_all head                                                               = None
  | LOOSER_THAN_IS.iter!.any (op -> op != &" or " and op != &" || " and op != &" and " and op != &" && " and condition.contains (*op)) = Some $ format "({condition})"
  | _                                                                                                                                  = Some condition.to_string!

row_of : &[String] -> usize -> Option usize
row_of lines at = 'done
  | lines[at].trim!.starts_with '|' = Some at
  | _                               =
    depth = guard_indent_of $ &lines[at]
    i     = at
    loop
      | i == 0 =
        break 'done None
      i -= 1
      above = lines[i].trim!
      | above.is_empty! or above.starts_with "--" or guard_indent_of (&lines[i]) >= depth = ()
      | above.starts_with '|' and above.ends_with " ="                                    = break 'done Some i
      | _                                                                                 = break 'done None

ladder_rows : &[String] -> usize -> usize -> Vec Row
ladder_rows lines head depth =
  first = head
  i     = head
  loop
    | i == 0 =
      break
    i -= 1
    above = lines[i].as_str!
    | above.trim!.is_empty! and is_row (&lines[next_code lines i]) depth =
      break

    | above.trim!.is_empty! or guard_indent_of above > depth = ()
    | is_row above depth                                     =
      first = i
      ()
    | _                                                      =
      break
  rows : Vec Row = Vec.new!
  at             = first
  loop
    | at >= lines.len! or not (is_row (&lines[at]) depth) =
      break
    span = rest_of lines (at + 1) $ depth + 1
    last =
      | span.1 > span.0 = span.1 - 1
      | _               = at
    rows.push (Row head: at last: last)
    at = last + 1
  rows

is_row : &str -> usize -> bool
is_row line depth = guard_indent_of line == depth and line.trim!.starts_with '|'

next_code : &[String] -> usize -> usize
next_code lines from = 'done
  at = from
  loop
    | at >= lines.len! or not lines[at].trim!.is_empty! =
      break 'done at
    at += 1

ends_in_exit : &[String] -> &Row -> bool
ends_in_exit lines row =
  line = lines[row.last].trim!
  word =
    | row.last == row.head = (line.rsplit " = ").next!.unwrap_or ""
    | _                    = line
  word == "continue" or word == "break" or word.starts_with "return" or word.starts_with "break "

catches_all : &str -> bool
catches_all head =
  first = (head.trim!.strip_prefix '|').map (rest -> rest.split_whitespace!.next!)
  first == Some (Some "_") or first == Some (Some "otherwise")

unit_for : &str -> String
unit_for line =
  | line.trim! == "continue"               = line.replacen "continue" "()" 1
  | line.trim_end!.ends_with " = continue" =
    cut = line.trim_end!.len! - "continue".len!
    format "{(&line[0..cut])}()"
  | _                                      = line.to_string!
```
