# `if` and `case` into guard rows

An older generation wrote `if … then … else` and `case … of`. The current one writes
both as rows of guards. This module is the migrator's rewrite of the two, working on
lines of source text, and it lists what it cannot rewrite so the migration report can
say so. [doc 101, The Generation Migrator](<../../../docs/101 - 103 - The Generation Migrator.md>) is the migrator's design, and `docs/MIGRATION.md` the guide the
refusal texts cite.

`value_ifs` rewrites every `if` in value position, working from the last line to the
first so an earlier rewrite does not move a later one.

```voltaic
pub(crate) const MULTI_LINE : &str = "an `if` whose condition spans lines: join the condition onto one line, or bind it first (docs/MIGRATION.md §6.5)"
pub(crate) const IN_EXPRESSION : &str = "an `if` inside an expression has no ladder spelling: bind it first (`shown =` over rows, then use `shown`; docs/MIGRATION.md §6.5)"
pub(crate) const CASE_ARMS : &str = "a `case` whose arms are not two columns past it (docs/MIGRATION.md §6.6)"
pub(crate) const CASE_ARM : &str = "a `case` arm the migration cannot split into a pattern and a body (docs/MIGRATION.md §6.6)"
pub(crate) const CASE_LONE : &str = "a `case` with one arm: one row is an `if let` with no `else`, and the binding `(P) = e` turns the one-arm `match` into a `let`, so the Rust changes: write the binding and review it (docs/MIGRATION.md §6.6)"
pub(crate) const CASE_TYPED : &str = "a typed `case` arm that also has a guard (docs/MIGRATION.md §6.6)"

pub(crate) value_ifs : &str -> String
value_ifs source =
  mut lines : Vec String = ((source.split '\n').map (l -> l.to_string!)).collect!
  at = lines.len!
  loop
    | at == 0 =
      break
    at -= 1
    | value_if_head (&lines[at]) is Some head = lift lines at $ &head
  lines.join "\n"
```

`case_ladders` does the same for `case`, appending to `refused` what it leaves.
`refusals` returns both lists in line order without changing anything.

```voltaic
pub(crate) case_ladders : &str -> &mut Vec (usize, String) -> String
case_ladders source refused =
  mut lines : Vec String = ((source.split '\n').map (l -> l.to_string!)).collect!
  at = lines.len!
  loop
    | at == 0 =
      break
    at -= 1
    | case_head (&lines[at]) is Some head = ladder lines at (&head) refused
  lines.join "\n"

pub(crate) refusals : &str -> Vec (usize, String)
refusals source =
  found = if_refusals source
  case_ladders source $ found
  found.sort_by_key (f -> f.0)
  found
```

`if_refusals` finds the `if`s that have no row spelling: one whose condition spans
lines, and one inside an expression.

```voltaic
if_refusals : &str -> Vec (usize, String)
if_refusals source =
  lines : Vec (&str) = (source.split '\n').collect!
  mut found = Vec.new!
  i = 0
  loop
    | not (i < lines.len!) =
      break
    line = lines[i]
    i += 1
    | is_blank_or_comment line = ()
    | _                        =
      body = line.trim_start!
      ind  = indent line
      | value_if_head line is Some head =
        | not head.4 = note found (i - 1) MULTI_LINE
        ()
      | _                               =
        | body.starts_with "if " and not (split_comment $ &body[3..body.len!]).2 or body.starts_with "else if " and not (split_comment $ &body[8..body.len!]).2 =
          note found (i - 1) MULTI_LINE
          ()
        | if_inside line ind                                                                                                                                    = note found (i - 1) IN_EXPRESSION
  found

if_inside : &str -> usize -> bool
if_inside line ind = 'done
  bytes   = line.as_bytes!
  scanned = outside line
  k       = 0
  loop
    | not (k < scanned.len!) =
      break
    at = scanned[k].0
    k += 1
    | scanned[k - 1].1 == 0 and starts_at line at "--" =
      break 'done false

    | not starts_at line at "if " or at > 0 and is_word_byte bytes[at - 1] or at == ind or at == ind + 5 and starts_at line ind "else if " = ()
    | _                                                                                                                                    =
      after = line[at + 3..line.len!].trim_start!
      | after.is_empty! or after.starts_with '=' or after.starts_with ':' or after.starts_with ')' or after.starts_with ',' = ()
      | _                                                                                                                   =
        break 'done true
  false
```

`value_if_head` recognises a line that binds or returns an `if`, and `lift` replaces it
and its branches by a row per branch.

```voltaic
value_if_head : &str -> Option (usize, String, String, String, bool)
value_if_head line = 'done
  | is_blank_or_comment line = None
  | _                        =
    scanned = outside line
    k       = 0
    loop
      | not (k < scanned.len!) =
        break
      at    = scanned[k].0
      depth = scanned[k].1
      k += 1
      | depth == 0 and starts_at line at "--" =
        break 'done None

      | depth == 0 and at > 0 and starts_at line at " if " and assigns (&line[0..at]) =
        split = split_comment $ &line[at + 4..line.len!]
        | split.0.is_empty! =
          break 'done None
        prefix = line[0..at].trim!.to_string!
        break 'done Some (indent line, prefix, split.0, split.1, split.2)
    None

assigns : &str -> bool
assigns text =
  head = text.trim_end!
  | not head.ends_with '=' or head.ends_with "==" or head.ends_with "!=" = false
  | head.ends_with "<="                                                  = head.ends_with "<<="
  | head.ends_with ">="                                                  = head.ends_with ">>="
  | _                                                                    = true

lift : &mut Vec String -> usize -> &(usize, String, String, String, bool) -> ()
lift lines at head = 'done
  ind = head.0
  | not head.4 = ()
  | _          =
    end    = at + 1
    j      = at + 1
    closed = false
    opened = first_code lines $ at + 1
    | opened >= lines.len! or indent (&lines[opened]) <= ind = ()
    | _                                                      =
      loop
        | not (j < lines.len!) =
          break
        text = lines[j].clone!
        j += 1
        | is_blank_or_comment $ &text = ()
        | _                           =
          width = indent $ &text
          | width > ind                                                  =
            end = j
            ()
          | width == ind and not closed and else_row (&text) is Some row =
            | not row.1 or end == at + 1 =
              break 'done ()
            closed = row.2
            end    = j
            ()
          | _                                                            =
            break
      pad = " ".repeat ind
      out : Vec String = Vec.new!
      out.push (format "{pad}{head.1}")
      out.push (row_text (ind + 2) (&head.2) $ &head.3)
      k = at + 1
      loop
        | not (k < end) =
          break
        text = &lines[k]
        k += 1
        | text.trim!.is_empty!                                                              =
          out.push text.clone!
          ()
        | not is_blank_or_comment text and indent text == ind and else_row text is Some row =
          out.push (format "{pad}  {row.0}")
          ()
        | _                                                                                 = out.push (format "  {text}")
      tail = lines.split_off end
      lines.truncate at
      lines.extend out
      lines.append (&mut tail)
      ()
    ()

first_code : &[String] -> usize -> usize
first_code lines from =
  j = from
  loop
    | not (j < lines.len! and is_blank_or_comment (&lines[j])) =
      break
    j += 1
  j

row_text : usize -> &str -> &str -> String
row_text width condition comment =
  pad = " ".repeat width
  | comment.is_empty! = format "{pad}| {condition} ="
  | _                 = format "{pad}| {condition} = {comment}"

else_row : &str -> Option (String, bool, bool)
else_row line =
  body = line.trim_start!
  | not body.starts_with "else" = None
  | _                           =
    rest = &body[4..body.len!]
    | not rest.is_empty! and not rest.starts_with ' ' = None
    | _                                               =
      tail = rest.trim_start!
      | tail.starts_with "if "                  =
        split = split_comment $ &tail[3..tail.len!]
        shown = row_text 0 (&split.0) $ &split.1
        Some (shown, split.2 and not split.0.is_empty!, false)
      | tail.is_empty! or tail.starts_with "--" =
        shown = row_text 0 "_" tail
        Some (shown, true, true)
      | _                                       = None

split_comment : &str -> (String, String, bool)
split_comment text = 'done
  scanned     = outside text
  depth : i32 = 0
  k           = 0
  loop
    | not (k < scanned.len!) =
      break
    at    = scanned[k].0
    depth = scanned[k].1
    k += 1
    | depth == 0 and starts_at text at "--" =
      break 'done (text[0..at].trim!.to_string!, text[at..text.len!].trim_end!.to_string!, true)
  (text.trim!.to_string!, String.new!, depth == 0)
```

`case_head` recognises a `case` and `ladder` rewrites its arms. An arm's pattern
becomes a test against the scrutinee, and a guard on the arm joins it with `&&`. The
arms it refuses are a lone arm, an arm it cannot split, arms not indented two columns
past the `case`, and a typed arm with a guard.

```voltaic
case_head : &str -> Option (usize, String, String)
case_head line =
  | is_comment line = None
  | _               =
    body = line.trim_end!
    ind  = indent line
    | not body.ends_with " of" or ind + 3 > body.len! = None
    | _                                               =
      rest      = &body[ind..body.len! - 3]
      at        = word_at rest "case "
      pre       = &rest[0..at]
      scrutinee = rest[at + 5..rest.len!].trim!
      | scrutinee.is_empty! or (pre.matches '"').count! % 2 == 1 or (top_at pre "--").is_some! = None
      | _                                                                                      = Some (ind, pre.to_string!, scrutinee.to_string!)

ladder : &mut Vec String -> usize -> &(usize, String, String) -> &mut Vec (usize, String) -> ()
ladder lines at head refused = 'done
  ind = head.0
  end = at + 1
  loop
    | not (end < lines.len! and (lines[end].trim!.is_empty! or indent (&lines[end]) > ind)) =
      break
    end += 1
  loop
    | not (end > at + 1 and lines[end - 1].trim!.is_empty!) =
      break
    end -= 1
  region : Vec String = lines[at + 1..end].to_vec!
  arms : Vec usize = Vec.new!
  first = None
  shallow = false
  k = 0
  loop
    | not (k < region.len!) =
      break
    text = &region[k]
    k += 1
    | text.trim!.is_empty! = ()
    | _                    =
      | indent text < ind + 2 =
        shallow = true

      | not is_comment text and first.is_none! =
        first = Some $ k - 1

      | not is_comment text and indent text == ind + 2 = arms.push (k - 1)
  | shallow or arms.is_empty! or first != arms.first!.copied! =
    note refused at CASE_ARMS
    ()
  | _                                                         =
    scrutinee =
      | has_top (&head.2) $ &["&&", "||", "$", "\\", " is ", "|>", " or ", ".."] = format "({head.2})"
      | _                                                                        = head.2.clone!
    | arms.len! == 1 =
      note refused at CASE_LONE
      ()
    | _              =
      rows : Vec (usize, Vec String) = Vec.new!
      a = 0
      loop
        | not (a < arms.len!) =
          break
        k = arms[a]
        a += 1
        Some parts = arm_parts $ region[k].trim! else
          note refused at CASE_ARM
          break 'done ()
        | arm_rows scrutinee (&parts) (ind + 2) is Some made =
          entry = (k, made)
          rows.push entry
        | _                                                  =
          note refused at CASE_TYPED
          break 'done ()
      stmt = head.1.is_empty!
      out : Vec String = Vec.new!
      k = 0
      loop
        | not (k < region.len!) =
          break
        text = region[k].clone!
        k += 1
        | text.trim!.is_empty! =
          | (next_filled region k).is_some_and (l -> indent l == ind + 2) = ()
          | _                                                             =
            out.push text
            ()
        | _                    =
          | rows.iter!.find (r -> r.0 == k - 1) is Some made =
            out.extend (made.1.iter!.cloned!)
            ()
          | _                                                = out.push text
      | not stmt =
        pad    = " ".repeat ind
        prefix = head.1.trim_end!
        tail   = lines.split_off end
        lines.truncate at
        lines.push (format "{pad}{prefix}")
        lines.extend out
        lines.append (&mut tail)
        ()
      | _        =
        shifted : Vec String = (out.iter!.map (l -> dedent l 2)).collect!
        sep_before = after_rows lines at ind
        sep_after = end < lines.len! and not lines[end].trim!.is_empty! and indent (&lines[end]) == ind and lines[end].trim_start!.starts_with "| "
        tail = lines.split_off end
        lines.truncate at
        | sep_before = lines.push String.new!
        lines.extend shifted
        | sep_after = lines.push String.new!
        lines.append (&mut tail)
        ()
      ()
    ()

after_rows : &[String] -> usize -> usize -> bool
after_rows lines at ind =
  j = at
  loop
    | not (j > 0 and not lines[j - 1].trim!.is_empty! and indent (&lines[j - 1]) > ind) =
      break
    j -= 1
  j > 0 and not lines[j - 1].trim!.is_empty! and indent (&lines[j - 1]) == ind and lines[j - 1].trim_start!.starts_with "| "

next_filled : &[String] -> usize -> Option (&String)
next_filled region from = ~region[from..region.len!].iter!.find (l -> not l.trim!.is_empty!)
```

`arm_parts` splits an arm into pattern, guard and body.

```voltaic
arm_rows : &str -> &(String, Option String, String) -> usize -> Option (Vec String)
arm_rows scrutinee parts width =
  pad      = " ".repeat width
  inner    = " ".repeat (width + 2)
  mut made = Vec.new!
  | top_at (&parts.0) " : " is Some colon =
    | parts.1.is_some! = None
    | _                =
      pattern = parts.0[0..colon].trim_end!
      kind    = parts.0[colon + 3..parts.0.len!].trim!
      name    = last_name pattern
      made.push (format "{pad}| {scrutinee} is {pattern} =")
      made.push (format "{inner}{name} : {kind} = {name}")
      | not parts.2.is_empty! = made.push (format "{inner}{parts.2}")
      Some made
  | _                                     =
    condition =
      | parts.0 == "_" and parts.1.is_none!                           = "_".to_string!
      | &parts.1 is Some guard and has_top guard (&["||", "$", "\\"]) = format "{scrutinee} is {parts.0} && ({guard})"
      | &parts.1 is Some guard                                        = format "{scrutinee} is {parts.0} && {guard}"
      | _                                                             = format "{scrutinee} is {parts.0}"
    | parts.2.is_empty! = made.push (format "{pad}| {condition} =")
    | _                 = made.push (format "{pad}| {condition} = {parts.2}")
    Some made

last_name : &str -> Option String
last_name pattern =
  word = (pattern.rsplit ((c : char) -> not (c.is_alphanumeric! or c == '_'))).next!.unwrap_or ""
  | word.is_empty! or not word.starts_with ((c : char) -> c.is_lowercase! or c == '_') or word.len! == pattern.len! = None
  | _                                                                                                               = Some $ word.to_string!

arm_parts : &str -> Option (String, Option String, String)
arm_parts text =
  bytes   = text.as_bytes!
  scanned = outside text
  arrow   = None
  k       = 0
  loop
    | not (k < scanned.len!) =
      break
    at = scanned[k].0
    k += 1
    | scanned[k - 1].1 == 0 and starts_at text at "->" and (at + 2 == bytes.len! or bytes[at + 2] == b' ') and (at == 0 or bytes[at - 1] == b' ') =
      arrow = Some at
      break
  split = arrow?
  head  = text[0..split].trim_end!.to_string!
  body  = text[split + 2..text.len!].trim!.to_string!
  guard = None
  | guard_bar (&head) is Some bar =
    guard = Some $ head[bar + 1..head.len!].trim!.to_string!
    head  = head[0..bar].trim_end!.to_string!

  | head.is_empty! or contains_outside (&head) b'\\' = None
  | _                                                = Some (head, guard, body)

guard_bar : &str -> Option usize
guard_bar head = 'done
  bytes   = head.as_bytes!
  k       = 0
  scanned = outside head
  loop
    | not (k < scanned.len!) =
      break
    at = scanned[k].0
    k += 1
    | scanned[k - 1].1 == 0 and bytes[at] == b'|' and at > 0 and bytes[at - 1] == b' ' and at + 1 < bytes.len! and bytes[at + 1] == b' ' =
      break 'done Some at
  None
```

The text tests the rewrites share. `outside` gives the bracket depth at each offset
that is outside a string, which is how a keyword inside a literal is skipped.

```voltaic
outside : &str -> Vec (usize, i32)
outside text =
  bytes = text.as_bytes!
  n = bytes.len!
  out : Vec (usize, i32) = Vec.new!
  depth : i32 = 0
  i = 0
  loop
    | not (i < n) =
      break

    | bytes[i] == b'"'                                                                                                             =
      i += 1
      loop
        | not (i < n and bytes[i] != b'"') =
          break

        | bytes[i] == b'\\' =
          i += 2
        | _                 =
          i += 1
      i += 1
      ()
    | bytes[i] == b'\'' and i + 2 < n and (bytes[i + 2] == b'\'' or bytes[i + 1] == b'\\' and i + 3 < n and bytes[i + 3] == b'\'') =
      | bytes[i + 1] == b'\\' =
        i += 4
      | _                     =
        i += 3
      ()
    | _                                                                                                                            =
      byte = bytes[i]
      | byte == b'(' or byte == b'[' or byte == b'{' =
        depth += 1
      | byte == b')' or byte == b']' or byte == b'}' =
        depth -= 1
      | _                                            = ()
      entry = (i, depth)
      out.push entry
      i += 1
  out

top_at : &str -> &str -> Option usize
top_at text needle = 'done
  scanned = outside text
  k       = 0
  loop
    | not (k < scanned.len!) =
      break
    at = scanned[k].0
    k += 1
    | scanned[k - 1].1 == 0 and starts_at text at needle =
      break 'done Some at
  None

has_top : &str -> &[&str] -> bool
has_top text needles = needles.iter!.any (needle -> (top_at text needle).is_some!)

contains_outside : &str -> u8 -> bool
contains_outside text wanted =
  bytes = text.as_bytes!
  (outside text).iter!.any (p -> bytes[p.0] == wanted)

starts_at : &str -> usize -> &str -> bool
starts_at text at needle =
  | text.as_bytes!.get (at..at + needle.len!) is Some window = window == needle.as_bytes!
  | _                                                        = false

word_at : &str -> &str -> Option usize
word_at text needle = 'done
  bytes = text.as_bytes!
  i     = 0
  loop
    | not (i < bytes.len!) =
      break

    | starts_at text i needle and (i == 0 or not is_word_byte bytes[i - 1]) =
      break 'done Some i
    i += 1
  None

is_word_byte : u8 -> bool
is_word_byte byte = byte.is_ascii_alphanumeric! or byte == b'_'

indent : &str -> usize
indent line = line.len! - (line.trim_start_matches ' ').len!

dedent : &str -> usize -> String
dedent line by =
  | indent line >= by = line[by..line.len!].to_string!
  | _                 = line.trim_start!.to_string!

is_blank_or_comment : &str -> bool
is_blank_or_comment line =
  body = line.trim_start!
  body.is_empty! or body.starts_with "--" or body.starts_with "{{-"

is_comment : &str -> bool
is_comment line =
  body = line.trim_start!
  body.starts_with "--" or body.starts_with "#[" or body.starts_with '@' or body.starts_with ')' or body.starts_with ']' or body.starts_with '}'

note : &mut Vec (usize, String) -> usize -> &str -> ()
note refused at reason =
  entry = (at + 1, reason.to_string!)
  refused.push entry

test "a value if becomes a binding over rows, every body two columns further in"
  assert_eq (value_ifs "f n =\n  x = if n > 0 -- positive\n    1\n  else if n == 0\n    0\n  else\n    -1\n  x\n") "f n =\n  x =\n    | n > 0 = -- positive\n      1\n    | n == 0 =\n      0\n    | _ =\n      -1\n  x\n"

test "a typed, mutable or compound value if keeps its left side"
  assert_eq (value_ifs "  mut x : u8 = if c\n    1\n  else\n    2\n") "  mut x : u8 =\n    | c =\n      1\n    | _ =\n      2\n"
  assert_eq (value_ifs "  x += if c\n    1\n  else\n    2\n") "  x +=\n    | c =\n      1\n    | _ =\n      2\n"

test "a comparison with if on its right is not a value if"
  source = "  same = a == if\n"
  assert_eq (value_ifs source) source

test "a value if over a condition that spans lines is left and refused"
  source = "f n =\n  x = if (n >\n      0)\n    1\n  else\n    2\n"
  assert_eq (value_ifs source) source
  found = refusals source
  assert_eq found.len! 1
  assert_eq found[0].0 2
  assert_eq found[0].1.as_str! MULTI_LINE

test "a statement if over a condition that spans lines is refused"
  found = refusals "f n =\n  if (n >\n      0)\n    say 1\n"
  assert_eq found.len! 1
  assert_eq found[0].0 2
  assert_eq found[0].1.as_str! MULTI_LINE

test "an if in argument position is refused, and a statement or value if is not"
  found = refusals "f n =\n  say (if n > 0\n    1\n  else\n    2)\n  if n > 0\n    say 3\n  else if n < 0\n    say 4\n  x = if n > 0\n    5\n  else\n    6\n  if = n\n"
  assert_eq found.len! 1
  assert_eq found[0].0 2
  assert_eq found[0].1.as_str! IN_EXPRESSION

test "an if named in a string or a comment is not refused"
  assert $ (refusals "f n =\n  say \"a (if b)\" -- say (if c)\n").is_empty!

test "a statement case becomes rows where the case stood"
  mut refused = Vec.new!
  assert_eq (case_ladders "f s =\n  case s of\n    Some x -> x\n\n    None -> 0\n" $ &mut refused) "f s =\n  | s is Some x = x\n  | s is None = 0\n"
  assert $ refused.is_empty!

test "a case in a binding keeps the binding and its rows stay put"
  mut refused = Vec.new!
  assert_eq (case_ladders "f s =\n  n = case s.get 0 of\n    Some x | *x > 1 -> *x\n    _ ->\n      0\n  n\n" $ &mut refused) "f s =\n  n =\n    | s.get 0 is Some x && *x > 1 = *x\n    | _ =\n      0\n  n\n"

test "a scrutinee with an operator and a guard with an or are bracketed"
  mut refused = Vec.new!
  assert_eq (case_ladders "  x = case a && b of\n    true | c || d -> 1\n    _ -> 0\n" $ &mut refused) "  x =\n    | (a && b) is true && (c || d) = 1\n    | _ = 0\n"

test "a statement case next to a ladder is separated from it by a blank line"
  mut refused = Vec.new!
  assert_eq (case_ladders "f s =\n  | s.is_none () =\n    say 0\n  case s of\n    Some x -> say x\n    None -> ()\n  | true =\n    say 1\n" $ &mut refused) "f s =\n  | s.is_none () =\n    say 0\n\n  | s is Some x = say x\n  | s is None = ()\n\n  | true =\n    say 1\n"

test "a typed arm binds its name with the type as the row's first line"
  mut refused = Vec.new!
  assert_eq (case_ladders "f r =\n  case r of\n    Ok v -> v\n    Err e : String -> e.len ()\n" $ &mut refused) "f r =\n  | r is Ok v = v\n  | r is Err e =\n    e : String = e\n    e.len ()\n"

test "a case the migration cannot spell is left and refused at its line"
  mut refused = Vec.new!
  source      = "f t =\n  case t of\n    (a, b) -> a + b\n  x = case t of\n  Some y -> y\n"
  assert_eq (case_ladders source $ &mut refused) source
  assert_eq refused.len! 2
  assert_eq refused[0].0 4
  assert_eq refused[0].1.as_str! CASE_ARMS
  assert_eq refused[1].0 2
  assert_eq refused[1].1.as_str! CASE_LONE

test "a nested case is respelled inside its arm"
  mut refused = Vec.new!
  assert_eq (case_ladders "f a b =\n  case a of\n    Some x ->\n      case b of\n        Some y -> x + y\n        None -> x\n    None -> 0\n" $ &mut refused) "f a b =\n  | a is Some x =\n    | b is Some y = x + y\n    | b is None = x\n  | a is None = 0\n"
```
