# Writing a function's early exits as its result, in place of `return`

[#526](<../../../../docs/141 - Names, Records and Declarations.md#72-return-culled-by-the-owners-ruling-of-2026-12-28>)
takes `return` out of Voltaic 4, by the owner's ruling of 2026-12-28: a function's value is
its last expression, and an early exit is written as a ladder row whose value is the result,
with the rest of the body under the row that lets it run. This rewrite does that for the
shapes doc 141 §7.2 names, wherever the `return` is in **tail position**: in the function's
body, or in a row of a ladder that is itself the last statement of a block in tail position.

- **The tail**: a `return v` that is already the last statement of a tail-position block,
  or the whole body of a row of a ladder that is, is written `v`.
- **A**, a pattern binding that falls back to `return`: `Some x = e else return v` and the
  rest of the block become the ladder `| e is Some x =` with the rest under it, and
  `| _ = v` after it; a fallback written as a block under `Some x = e else`, ending in the
  `return`, becomes the `| _ =` row's body.
- **B**, a ladder whose every row ends in an exit and at least one row in `return`: each
  `return v` becomes `v`, and the rest of the block becomes the ladder's `| _ =` row.

A bare `return`, or `return ()`, is written `()`, and its function returns `()`, so a rest
moved under a row in such a function ends in `()` when it does not already: its last call is
the arm's value now, not a statement. A row that ends in `panic`, `unreachable`, `todo` or
`unimplemented` counts as an exit, since nothing after it runs.

A `return` anywhere else is not rewritten: the file keeps the sites the shapes reached, and
each one left is reported as `manual` with its line and its class (`left_for_hand`), as
`continue` reports its own (#710), so a crate's run writes what it can and lists the rest
for a hand edit rather than refusing every file that holds one. The classes: out of a loop; inside a binding's value, a lambda or
another expression that is not the function's result; in a guard binding with `mut`, a type
or a pattern over several lines; in a ladder with a row that falls through or a `| _ =` row
already; or nested in a row of a ladder that more of the body follows (doc 141's shape C
for `continue`). A `return` inside a `rust` block is Rust and is not read.

The emitted Rust is not the same, since `let … else { return v; }` becomes a `match` and
`return v;` a tail expression, so no byte-identical gate can hold it: the gate is `Tests`,
as for `continue`, and the crate's tests must be unchanged in count and result at the
crossing ([doc 138 §3.5](<../../../../docs/138 - Voltaic 4 Plan of Plans.md#35-phase-3--the-turn-4-has-the-reasoning>)).
It runs **after #511's shadow rename and after `continue`'s rewrite**, whose rows it would
otherwise interleave, for the reason `continue` gives: the rest moves one scope deeper.

`RETURN_TAIL` is the registry's entry and `return_rewrite` its run: it tries the last site
in the file first and then each one above it, so a site's rest is restructured before the
site above it moves it. An edit that would add a binding the 4.0 reading takes for an
assignment ([`shadow_rename`](shadow_rename.vlt.md)'s `assigning_bindings`) is undone, and its site left
for a hand edit (`left_for`): a cursor rebound in the moved rest, `it = …`, would otherwise
assign to the outer `it` and still build (#775).

```voltaic
import std.path.Path

import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub RETURN_TAIL : Rewrite = Rewrite
  name: "return"
  ticket: 526
  reads: Reads.Syntax
  gate: GateShape.Tests
  admits: &[]
  run: return_rewrite

return_rewrite : &Path -> &str -> Result Rewritten Refusal
return_rewrite _path text =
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
  left : Vec Refusal = ((remaining lines.as_slice!).iter!.map (at -> left_for held.as_slice! lines.as_slice! $ *at)).collect!
  done = Rewritten
    text: lines.join "\n"
    manual: left
    ...Rewritten.default!
  Ok done

left_for : &[String] -> &[String] -> usize -> Refusal
left_for held lines at =
  | held.iter!.any (line -> line == lines[at].trim!) = Refusal line: (Some $ at + 1) reason: (String.from REBINDS)
  | _                                                = left_for_hand lines at

REBINDS : &str
REBINDS = "manual: a `return` left for a hand edit (#526): moving the rest of the body under a row would turn a rebinding in it into an assignment to the outer name, which 4.0 reads an inner-scope `=` as (#511, #775): rename the rebinding, then rewrite the `return`"

last_site : &[String] -> usize -> Option usize
last_site lines before = 'done
  at = before
  loop
    | at == 0 =
      break 'done None
    at -= 1
    | site_of lines at != Site.Absent =
      break 'done Some at

remaining : &[String] -> Vec usize
remaining lines = 'done
  out : Vec usize = Vec.new!
  at = 0
  loop
    | at >= lines.len!                =
      break 'done out
    | site_of lines at != Site.Absent = out.push at
    at += 1
```

A line is a site in one of three ways: a statement that is a `return`, a ladder row whose
whole body on its line is one, or a pattern binding whose fallback is one. A comment line
and a line inside a `rust` block are not.

```voltaic
@derive Debug Clone Copy PartialEq Eq
data Site
  = Absent
  | Statement
  | InlineRow
  | Guard

site_of : &[String] -> usize -> Site
site_of lines at =
  trimmed = lines[at].trim!
  | trimmed.starts_with "--" or in_rust lines at = Site.Absent
  | is_return trimmed                            = Site.Statement
  | trimmed.starts_with '|'                      = row_site trimmed
  | (guard_split trimmed).is_some!               = Site.Guard
  | _                                            = Site.Absent

row_site : &str -> Site
row_site row =
  | (row_body row).is_some_and (body -> is_return $ &body) = Site.InlineRow
  | _                                                      = Site.Absent

is_return : &str -> bool
is_return text = text == "return" or text.starts_with "return "

without_return : &str -> String
without_return text =
  value = text.trim!.strip_prefix "return"
  | value.is_none! = text.trim!.to_string!
  | _              =
    rest = (value.unwrap_or "").trim!
    | rest.is_empty! = String.from "()"
    | _              = rest.to_string!

returns_unit : &str -> bool
returns_unit text = without_return text == "()"

row_body : &str -> Option String
row_body row =
  inner = row.strip_prefix '|'
  eq    = top_level_equals inner
  body  = inner[eq + 1..inner.len!].trim!
  | body.is_empty! = None
  | _              = Some body.to_string!

in_rust : &[String] -> usize -> bool
in_rust lines at = 'done
  up = opener lines at
  loop
    Some i = up else break 'done false
    above = lines[i].trim!
    | above == "rust" or above.ends_with " rust" =
      break 'done true
    up = opener lines i
```

The shape of the text around a line. `opener` is the line a line's block hangs from, the
first shallower line above it that is not blank or a comment, and `following` the next
statement after a line, the first such line below it at its indentation or shallower.
`last_in_block` says that nothing follows a statement in its block, reading a row as the
whole ladder it is in: its sibling rows, each directly under the one before, belong to it,
and a blank line before a row starts another ladder. A `where` line ends a body.

```voltaic
indent_of : &str -> usize
indent_of line = line.len! - line.trim_start!.len!

skipped : &str -> bool
skipped line =
  trimmed = line.trim!
  trimmed.is_empty! or trimmed.starts_with "--"

opener : &[String] -> usize -> Option usize
opener lines at = 'done
  depth = indent_of $ &lines[at]
  i     = at
  loop
    | i == 0 =
      break 'done None
    i -= 1
    | not skipped (&lines[i]) and indent_of (&lines[i]) < depth =
      break 'done Some i

following : &[String] -> usize -> Option usize
following lines at = 'done
  depth = indent_of $ &lines[at]
  i     = at + 1
  loop
    | i >= lines.len!                                            =
      break 'done None
    | not skipped (&lines[i]) and indent_of (&lines[i]) <= depth =
      break 'done Some i
    i += 1

is_row : &str -> bool
is_row line = line.trim!.starts_with '|'

sibling : &[String] -> usize -> usize -> bool
sibling lines next depth = indent_of (&lines[next]) == depth and is_row (&lines[next]) and not lines[next - 1].trim!.is_empty!

last_in_block : &[String] -> usize -> bool
last_in_block lines at = 'done
  depth = indent_of $ &lines[at]
  row   = is_row $ &lines[at]
  prior = at
  loop
    Some next = following lines prior else break 'done true
    | indent_of (&lines[next]) < depth or lines[next].trim! == "where" =
      break 'done true
    | row and sibling lines next depth                                 =
      prior = next
    | _                                                                =
      break 'done false
```

`tail_block` says that a block's value is the function's: the block of a function head, at
the left margin or a member of a class or instance block there, or of a ladder row whose
ladder is the last statement of a block that is itself in tail position. Anything else, a
binding, a loop, a lambda or a `where` local, holds a value that is not the result.

```voltaic
tail_block : &[String] -> Option usize -> bool
tail_block lines head =
  | head is Some at =
    trimmed = lines[at].trim!
    | trimmed.starts_with '|'     = trimmed.ends_with " =" and last_in_block lines at and tail_block lines (opener lines at)
    | indent_of (&lines[at]) == 0 = function_head trimmed
    | _                           =
      | opener lines at is Some up = indent_of (&lines[up]) == 0 and member_block lines[up].trim! and function_head trimmed
      | _                          = false
  | _               = false

function_head : &str -> bool
function_head trimmed = not NOT_A_HEAD.iter!.any (word -> trimmed.starts_with (*word)) and not trimmed.ends_with " rust" and trimmed != "rust"

member_block : &str -> bool
member_block trimmed = MEMBER_BLOCKS.iter!.any (word -> trimmed.starts_with (*word))

NOT_A_HEAD : [&str; 18] = ["data ", "pub data ", "pub(crate) data ", "type ", "pub type ", "pub(crate) type ", "class ", "pub class ", "pub(crate) class ", "instance ", "pub instance ", "import ", "pub import ", "module ", "pub module ", "pub(crate) module ", "@", "errors "]
MEMBER_BLOCKS : [&str; 10] = ["class ", "pub class ", "pub(crate) class ", "instance ", "pub instance ", "data ", "pub data ", "pub(crate) data ", "errors ", "pub errors "]

in_loop : &[String] -> usize -> bool
in_loop lines at = 'done
  up = opener lines at
  loop
    Some i = up else break 'done false
    above = lines[i].trim!
    | above == "loop" or above.ends_with " loop" or above.starts_with "for " =
      break 'done true
    up = opener lines i
```

`rewritten_site` applies the shape a site has, if any, and says whether it changed the
lines. A `return` already in tail position loses its keyword (`dropped_in_place`); one that
ends a row of a ladder in a tail-position block takes shape B (`ladder_site`); a guard takes
shape A (`guard_site`).

```voltaic
rewritten_site : &mut Vec String -> usize -> bool
rewritten_site lines at =
  kind = site_of lines.as_slice! at
  | kind == Site.Guard     = guard_site lines at
  | kind == Site.InlineRow = row_return lines at
  | kind == Site.Statement = statement_return lines at
  | _                      = false

statement_return : &mut Vec String -> usize -> bool
statement_return lines at =
  | not last_in_block lines.as_slice! at = false
  | _                                    =
    | opener lines.as_slice! at is Some head =
      | tail_block lines.as_slice! $ Some head                                                                        = dropped_in_place lines at
      | is_row (&lines[head]) and tail_block lines.as_slice! (opener lines.as_slice! head)                            = ladder_site lines head
      | (block_guard_split $ lines[head].trim!).is_some! and tail_block lines.as_slice! (opener lines.as_slice! head) = block_guard_site lines head at
      | _                                                                                                             = false
    | _                                      = false

row_return : &mut Vec String -> usize -> bool
row_return lines at =
  | not tail_block lines.as_slice! (opener lines.as_slice! at) = false
  | last_in_block lines.as_slice! at                           = dropped_in_place lines at
  | _                                                          = ladder_site lines at

dropped_in_place : &mut [String] -> usize -> bool
dropped_in_place lines at =
  lines[at] = returned_as_value $ &lines[at]
  true

returned_as_value : &str -> String
returned_as_value line =
  pad     = &line[0..indent_of line]
  trimmed = line.trim!
  | is_return trimmed = format "{pad}{(without_return trimmed)}"
  | _                 =
    | row_body trimmed is Some body =
      | not is_return (&body) = line.to_string!
      | _                     =
        kept = line.trim_end!
        cut  = kept.len! - body.len!
        format "{(&kept[0..cut])}{(without_return $ &body)}"
    | _                             = line.to_string!
```

The rest of a block. `rest_of` is the lines after `from` that belong to the same block: until
the first line, not blank, shallower than it, or a `where` at its indentation, with trailing
blank lines left where they are. `deeper` moves lines two columns in. `unit_tailed` ends a
moved rest with `()` when its function returns `()` and the rest does not end in it already.

```voltaic
rest_of : &[String] -> usize -> usize -> (usize, usize)
rest_of lines from depth =
  end = from
  i   = from
  loop
    | i >= lines.len!                                                                               =
      break
    | lines[i].trim!.is_empty!                                                                      =
      i += 1
      ()
    | indent_of (&lines[i]) < depth or indent_of (&lines[i]) == depth and lines[i].trim! == "where" =
      break
    | _                                                                                             =
      i += 1
      end = i
  (from, end)

deeper : &[String] -> usize -> Vec String
deeper lines by =
  pad = " ".repeat by
  (lines.iter!.map (line -> deepened line $ &pad)).collect!

deepened : &String -> &str -> String
deepened line pad =
  | line.trim!.is_empty! = line.clone!
  | _                    = format "{pad}{line}"

unit_tailed : &mut Vec String -> usize -> ()
unit_tailed moved depth =
  pad   = " ".repeat depth
  last  = moved.iter!.rev!.find (line -> not skipped line and indent_of line == depth)
  ended = last.is_some_and (line -> line.trim! == "()")
  | not ended = moved.push (format "{pad}()")
```

Shape A. `guard_split` splits `pat = e else return v` at its first `=` outside brackets into
the pattern, the value and the fallback, and `plain_guard` declines a pattern with `mut` or a
type, an unbalanced one (a multi-line pattern's last line) and an unbalanced fallback. The
guard line becomes the row and the rest moves two columns in under it, with `()` when there
is no rest, and `| _ = v` follows. A row directly after a ladder would join it as another
row, so a blank line goes first (`after_a_ladder`). `tested` brackets a value holding an
operator looser than `is` (`$`, `||`, `&&`, `??`), which would otherwise take the pattern
test as its operand. A fallback written as a block under `pat = e else`, ending in the
`return`, is the same shape (`block_guard_site`): the block, its `return` written as its
value, becomes the `| _ =` row's body where it already stands.

```voltaic
guard_site : &mut Vec String -> usize -> bool
guard_site lines at =
  | not tail_block lines.as_slice! (opener lines.as_slice! at) = false
  | _                                                          =
    | (guard_split $ lines[at].trim!) is Some parts =
      | not plain_guard (&parts.0) (&parts.2) = false
      | _                                     =
        depth = indent_of $ &lines[at]
        pad = " ".repeat depth
        span = rest_of lines.as_slice! (at + 1) depth
        moved = deeper (&lines[span.0..span.1]) 2
        scrutinee = tested $ &parts.1
        fallback = without_return $ &format "return {parts.2}"
        replaced : Vec String = Vec.new!
        | after_a_ladder lines.as_slice! at = replaced.push String.new!
        replaced.push (format "{pad}| {scrutinee} is {parts.0} =")
        | moved.is_empty!  = moved.push (format "{pad}  ()")
        | fallback == "()" = unit_tailed moved $ depth + 2
        replaced.extend moved
        replaced.push (format "{pad}| _ = {fallback}")
        tail = lines.split_off span.1
        lines.truncate at
        lines.extend replaced
        lines.extend tail
        true
    | _                                             = false

block_guard_site : &mut Vec String -> usize -> usize -> bool
block_guard_site lines head exit =
  | (block_guard_split $ lines[head].trim!) is Some parts =
    | not plain_guard (&parts.0) "" = false
    | _                             =
      depth = indent_of $ &lines[head]
      pad   = " ".repeat depth
      block = rest_of lines.as_slice! (head + 1) $ depth + 1
      | exit < block.0 or exit >= block.1 = false
      | _                                 =
        unit = returns_unit $ lines[exit].trim!
        lines[exit] = returned_as_value $ &lines[exit]
        fallback : Vec String = lines[block.0..block.1].to_vec!
        span = rest_of lines.as_slice! block.1 depth
        moved = deeper (&lines[span.0..span.1]) 2
        scrutinee = tested $ &parts.1
        replaced : Vec String = Vec.new!
        | after_a_ladder lines.as_slice! head = replaced.push String.new!
        replaced.push (format "{pad}| {scrutinee} is {parts.0} =")
        | moved.is_empty! = moved.push (format "{pad}  ()")
        | unit            = unit_tailed moved $ depth + 2
        replaced.extend moved
        replaced.push (format "{pad}| _ =")
        replaced.extend fallback
        tail = lines.split_off span.1
        lines.truncate head
        lines.extend replaced
        lines.extend tail
        true
  | _                                                     = false

block_guard_split : &str -> Option (String, String)
block_guard_split line =
  | line.starts_with '|' = None
  | _                    =
    head    = line.strip_suffix " else"
    eq      = top_level_equals head
    pattern = head[0..eq].trim!
    value   = head[eq + 1..head.len!].trim!
    | pattern.is_empty! or value.is_empty! = None
    | _                                    = Some (pattern.to_string!, value.to_string!)

guard_split : &str -> Option (String, String, String)
guard_split line =
  | line.starts_with '|' = None
  | _                    =
    cut   = line.find " else return"
    after = &line[cut + " else return".len!..line.len!]
    | not after.is_empty! and not after.starts_with ' ' = None
    | _                                                 =
      head    = &line[0..cut]
      eq      = top_level_equals head
      pattern = head[0..eq].trim!
      value   = head[eq + 1..head.len!].trim!
      | pattern.is_empty! or value.is_empty! = None
      | _                                    = Some (pattern.to_string!, value.to_string!, after.trim!.to_string!)

plain_guard : &str -> &str -> bool
plain_guard pattern fallback = not pattern.starts_with "mut " and not pattern.contains " : " and balanced pattern and balanced fallback

after_a_ladder : &[String] -> usize -> bool
after_a_ladder lines at = 'done
  | at == 0 or lines[at - 1].trim!.is_empty! = false
  | _                                        =
    depth = indent_of $ &lines[at]
    i     = at
    loop
      | i == 0 =
        break 'done false
      i -= 1
      | skipped (&lines[i]) or indent_of (&lines[i]) > depth = ()
      | _                                                    =
        break 'done indent_of (&lines[i]) == depth and is_row (&lines[i])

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

balanced : &str -> bool
balanced text =
  opened = (text.chars!.filter (c -> opens_bracket $ *c)).count!
  closed = (text.chars!.filter (c -> closes_bracket $ *c)).count!
  opened == closed

tested : &str -> String
tested value =
  | LOOSER_THAN_IS.iter!.any (op -> value.contains (*op)) = format "({value})"
  | _                                                     = value.to_string!

LOOSER_THAN_IS : [&str; 4] = [" $ ", " || ", " && ", " ?? "]

opens_bracket : char -> bool
opens_bracket c = c == '(' or c == '[' or c == '{'

closes_bracket : char -> bool
closes_bracket c = c == ')' or c == ']' or c == '}'
```

Shape B. `ladder_site` takes the ladder a row is in, `ladder_rows` its rows from the first,
each with the line of its last statement: the row line itself when its body is on it,
otherwise the last line of its body at the body's indentation. Every row must end in an exit,
since a row that falls through would also run the rest, and none may be a `| _ =` already.
Each `return` becomes its value, and the rest, without the blank lines that led it, becomes
a `| _ =` row.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data Arm
  pub head usize
  pub last usize
  pub end  usize

ladder_site : &mut Vec String -> usize -> bool
ladder_site lines head =
  depth = indent_of $ &lines[head]
  rows  = ladder_rows lines.as_slice! head
  | rows.is_empty! or rows.iter!.any (row -> not ends_in_exit (&lines[row.last]) or catches_all (&lines[row.head])) = false
  | _                                                                                                               =
    unit = rows.iter!.any (row -> returns_unit $ &exit_text (&lines[row.last]))
    it = rows.iter!
    loop
      Some row = it.next! else break
      lines[row.last] = returned_as_value $ &lines[row.last]
    last = rows[rows.len! - 1].end
    span = rest_of lines.as_slice! last depth
    | span.0 == span.1 = true
    | _                =
      start = (next_code lines.as_slice! span.0).min span.1
      moved = deeper (&lines[start..span.1]) 2
      | unit = unit_tailed moved $ depth + 2
      pad = " ".repeat depth
      replaced : Vec String = [format "{pad}| _ ="].to_vec!
      replaced.extend moved
      tail = lines.split_off span.1
      lines.truncate span.0
      lines.extend replaced
      lines.extend tail
      true

ladder_rows : &[String] -> usize -> Vec Arm
ladder_rows lines head =
  depth = indent_of $ &lines[head]
  first = head
  i     = head
  loop
    | i == 0 =
      break
    i -= 1
    above = lines[i].as_str!
    | above.trim!.is_empty! and is_row (&lines[next_code lines i]) =
      break

    | skipped above or indent_of above > depth  = ()
    | indent_of above == depth and is_row above =
      first = i
      ()
    | _                                         =
      break
  rows : Vec Arm = Vec.new!
  at             = first
  loop
    end = (following lines at).unwrap_or lines.len!
    rows.push (Arm head: at last: (last_statement lines at end) end: (body_end lines at end))
    | end >= lines.len! or not sibling lines end depth =
      break
    at = end
  rows

last_statement : &[String] -> usize -> usize -> usize
last_statement lines head end = 'done
  | (row_body $ lines[head].trim!).is_some! or end <= head + 1 = head
  | _                                                          =
    base = indent_of $ &lines[next_code lines $ head + 1]
    last = head
    i    = head + 1
    loop
      | i >= end                                                  =
        break 'done last
      | not skipped (&lines[i]) and indent_of (&lines[i]) == base =
        last = i
      i += 1

body_end : &[String] -> usize -> usize -> usize
body_end lines head end = 'done
  at = end
  loop
    | at <= head + 1 or not lines[at - 1].trim!.is_empty! =
      break 'done at
    at -= 1

next_code : &[String] -> usize -> usize
next_code lines from = 'done
  at = from
  loop
    | at >= lines.len! or not lines[at].trim!.is_empty! =
      break 'done at
    at += 1

exit_text : &str -> String
exit_text line =
  trimmed = line.trim!
  | trimmed.starts_with '|' = (row_body trimmed).unwrap_or_default!
  | _                       = trimmed.to_string!

ends_in_exit : &str -> bool
ends_in_exit line =
  text = exit_text line
  is_return text or DIVERGING.iter!.any (word -> text == *word or text.starts_with (&format "{word} ") or text.starts_with (&format "{word}!"))

DIVERGING : [&str; 4] = ["panic", "unreachable", "todo", "unimplemented"]

catches_all : &str -> bool
catches_all head =
  trimmed = head.trim!
  after   = (trimmed.trim_start_matches '|').trim_start!
  | after.starts_with "otherwise " = true
  | _                              = after.starts_with '_' and after[1..after.len!].trim_start!.starts_with '='
```

`left_for_hand` is the manual site for a `return` no shape reaches: its line and its class.

```voltaic
left_for_hand : &[String] -> usize -> Refusal
left_for_hand lines at =
  kind = class_of lines at
  Refusal
    line: Some $ at + 1
    reason: format "manual: a `return` left for a hand edit (#526): {kind}"

class_of : &[String] -> usize -> &'static str
class_of lines at =
  | in_loop lines at                                                                                                                = "a value return out of a loop, which no ladder row can say: write the loop as a search (`find`, `find_map`, `any`) or a fold (`try_fold`)"
  | site_of lines at == Site.Guard and (guard_split $ lines[at].trim!).is_some_and (parts -> not plain_guard (&parts.0) (&parts.2)) = "a guard binding with `mut`, a type or a pattern over several lines"
  | not chain_of_rows lines at                                                                                                      = "inside a binding's value, a lambda or another expression that is not the function's result"
  | _                                                                                                                               =
    ladder =
      | site_of lines at == Site.Statement = (opener lines at).and_then (head -> opener lines head)
      | _                                  = opener lines at
    | tail_block lines ladder = "in a ladder with a row that falls through or a `| _ =` row already, so the rest of the body cannot move under one"
    | _                       = "nested in a ladder row that more of the body follows, so it is not the function's result (doc 141's shape C)"

chain_of_rows : &[String] -> usize -> bool
chain_of_rows lines at = 'done
  up = opener lines at
  loop
    Some i = up else break 'done false
    trimmed = lines[i].trim!
    | indent_of (&lines[i]) == 0                                           =
      break 'done function_head trimmed
    | not trimmed.starts_with '|' and (block_guard_split trimmed).is_none! =
      break 'done (opener lines i).is_some_and (j -> indent_of (&lines[j]) == 0 and member_block lines[j].trim!)
    up = opener lines i
```
