# Sorting files for migration

Before `voltaic migrate` rewrites a file it says how much of the file it can rewrite by
itself. This module reads the source as lines, looks for the spellings an older
generation used, and sorts each into `Auto`, `Review` or `Manual`. A file's class is the
worst of its findings. [doc 101, The Generation Migrator](<../../../docs/101 - 103 - The Generation Migrator.md>) is the migrator's design.

`Class` orders the three, so the worst is the maximum.

```voltaic
import std::fmt::{Display, Formatter, Result}
```

A `Marker` is one spelling to look for: the text, the construct's name for the report,
its class, and a `Position` saying whether the text counts anywhere in the line, only at
its end, or only at its start.

```voltaic
@derive Debug Clone Copy PartialEq Eq PartialOrd Ord Hash
pub data Class
  = Auto
  | Review
  | Manual

instance Display Class
  fmt : &Self -> &mut Formatter<'_> -> Result
  fmt it f =
    | it is Class::Auto   = write! \-> f \-> "auto"
    | it is Class::Review = write! \-> f \-> "review"
    | it is Class::Manual = write! \-> f \-> "manual"

@derive Debug Clone Copy PartialEq Eq
pub data Position
  = Anywhere
  | AtEnd
  | AtStart

@derive Debug Clone PartialEq Eq
pub data Marker
  pub needle    String
  pub construct String
  pub kind      Class
  pub position  Position
```

`markers` is the table.

```voltaic
pub markers : Vec Marker
markers =
  mut found = Vec::new ()
  at_end (&mut found) "do" "a `do` block" Class::Auto
  add (&mut found) "Option<Option<" "a nested optional" Class::Manual
  add (&mut found) "FieldNames" "`FieldNames` in a derive template" Class::Manual
  add (&mut found) "Fields" "`Fields` in a derive template" Class::Manual
  add (&mut found) "__vlt_" "a generated identifier named by hand" Class::Manual
  add (&mut found) ".and_then" "`.and_then` over a std shape" Class::Review
  add (&mut found) "where" "a `where` group" Class::Review
  add (&mut found) "|>" "the `|>` pipeline" Class::Auto
  add (&mut found) ">>>" "forward composition" Class::Manual
  add (&mut found) "<<<" "reverse composition" Class::Manual
  add (&mut found) "otherwise" "`otherwise`" Class::Auto
  add (&mut found) "newtype " "`newtype`" Class::Auto
  add (&mut found) "errors " "`errors`" Class::Auto
  add (&mut found) "deriving " "`deriving`" Class::Auto
  add (&mut found) "instance " "an `instance` header" Class::Auto
  add (&mut found) "import " "`import`" Class::Auto
  add (&mut found) "pub " "`pub`" Class::Auto
  add (&mut found) "module " "`module`" Class::Auto
  add (&mut found) "async " "`async`" Class::Auto
  add (&mut found) ".await" "`await`" Class::Auto
  add (&mut found) "catch " "`catch`" Class::Auto
  add (&mut found) "&mut " "an explicit `&mut`" Class::Auto
  at_start (&mut found) "if" "an `if` statement" Class::Review
  at_start (&mut found) "while" "a `while` loop" Class::Review
  at_start (&mut found) "for" "a `for` loop" Class::Review
  add (&mut found) "case" "a `case` expression" Class::Review
  at_start (&mut found) "guard" "a `guard`" Class::Auto
  at_start (&mut found) "until" "an `until` loop" Class::Auto
  found

add into needle construct kind = at into needle construct kind Position::Anywhere

at_end into needle construct kind = at into needle construct kind Position::AtEnd

at_start into needle construct kind = at into needle construct kind Position::AtStart

at : &mut Vec Marker -> &str -> &str -> Class -> Position -> ()
at into needle construct kind position =
  into.push (Marker {
    needle = needle.to_string (),
    construct = construct.to_string (),
    kind,
    position,
  })
  ()
```

A `Finding` is one hit with its line, and a `Verdict` the file's class with all of them.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Finding
  pub line      usize
  pub construct String
  pub kind      Class

@derive Debug Clone PartialEq Eq
pub data Verdict
  pub kind     Class
  pub findings (Vec Finding)

  pub of_class : Class -> Vec (&Finding)
  of_class wanted = (findings.iter ().filter (\f -> f.kind == wanted)).collect ()
```

`classify` tests every line that is not a comment against every marker.

```voltaic
pub classify : &str -> Verdict
classify source =
  table        = markers ()
  mut findings = Vec::new ()
  mut worst    = Class::Auto
  mut it = source.lines ().enumerate ()
  loop
    Some pair = it.next () else break
    text = pair.1
    | is_comment text =
      continue
    mut it1 = table.iter ()
    loop
      Some marker = it1.next () else break
      | hits text marker =
        | marker.kind > worst =
          worst := marker.kind
        construct =
          | marker.needle == "where" && refinement_line text = "a refinement".to_string ()
          | _                                                = marker.construct.clone ()
        findings.push (Finding {
          line = pair.0 + 1,
          construct,
          kind = marker.kind,
        })
  Verdict {
    kind = worst,
    findings,
  }

refinement_line : &str -> bool
refinement_line text =
  | text.trim_start ().starts_with "data " =
    return true
  Some at = text.find " where " else return false
  before = text.split_at at
  opened = (before.0.matches "(").count ()
  closed = (before.0.matches ")").count ()
  opened > closed

pub const KEPT_AS_WRITTEN : &str = "a nested optional, kept as written: pass 2 must not infer over it"
```

`classify_code` is the stricter reading. It blanks strings and macro bodies first so
their contents cannot hit a marker, finds composition operators by token, and relabels a
nested optional as kept for review.

```voltaic
pub classify_code : &str -> Verdict
classify_code source =
  blanked      = code_only source
  found        = classify $ &blanked
  mut findings = Vec::new ()
  mut worst    = Class::Auto
  mut it = found.findings.iter ()
  loop
    Some finding = it.next () else break
    | finding.construct == "forward composition" || finding.construct == "reverse composition" =
      continue
    mut kept = finding.clone ()
    | kept.construct == "a nested optional" =
      kept.kind := Class::Review
      kept.construct := KEPT_AS_WRITTEN.to_string ()

    | kept.kind > worst =
      worst := kept.kind
    findings.push kept
  mut it = (composed source).into_iter ().chain (refused source)
  loop
    Some finding = it.next () else break
    | finding.kind > worst =
      worst := finding.kind
    findings.push finding
  findings.sort_by_key (\f -> f.line)
  Verdict {
    kind = worst,
    findings,
  }

pub const COMPOSITION : &str = "composition, which row 99 wave 3 deleted: write it as a lambda (docs/MIGRATION.md §6.4)"

composed : &str -> Vec Finding
composed source =
  Ok tokens = voltaic_lexer::lex source else return Vec::new ()
  mut found = Vec::new ()
  mut it = tokens.iter ().enumerate ()
  loop
    Some pair = it.next () else break
    | !is_composition (&pair.1.kind) =
      continue

    | tokens.get (pair.0 + 1) is Some next && opens_an_operand (&next.kind) =
      at   = pair.1.span.0
      line = (source[0..at].matches '\n').count () + 1
      found.push (Finding {
        line,
        construct = COMPOSITION.to_string (),
        kind = Class::Manual,
      })
  found

refused : &str -> Vec Finding
refused source = ((crate::ladder::refusals $ &blanked source is_macro_body).into_iter ().map manual_finding).collect ()

is_macro_body : &TokenKind -> bool
is_macro_body (TokenKind::MacroBody { .. }) = true
is_macro_body _ = false

manual_finding : (usize, String) -> Finding
manual_finding refusal = Finding {
  line = refusal.0,
  construct = refusal.1,
  kind = Class::Manual,
}

is_composition : &TokenKind -> bool
is_composition (TokenKind::Compose or TokenKind::ComposeBack) = true
is_composition _ = false

opens_an_operand : &TokenKind -> bool
opens_an_operand (TokenKind::Ident _ or TokenKind::Dot or TokenKind::LParen or TokenKind::Backslash) = true
opens_an_operand _ = false
```

`code_only` returns the source with literals blanked to spaces, keeping every offset.

```voltaic
pub code_only : &str -> String
code_only source = blanked source is_literal

blanked : &str -> (&TokenKind -> bool) -> String
blanked source hidden =
  Ok tokens = voltaic_lexer::lex source else return source.to_string ()
  mut bytes = source.as_bytes ().to_vec ()
  mut it = tokens.iter ()
  loop
    Some token = it.next () else break
    | !hidden (&token.kind) =
      continue
    last  = token.span.1
    end   = last.min (bytes.len ())
    mut i = token.span.0
    loop
      | !(i < end) =
        break

      | bytes[i] != b'\n' =
        bytes[i] := b' '
      i += 1
  shown = String::from_utf8_lossy $ &bytes
  shown.into_owned ()

is_literal : &TokenKind -> bool
is_literal (TokenKind::Str { .. } or TokenKind::RawStr { .. } or TokenKind::ByteStr _ or TokenKind::CStr _) = true
is_literal _ = false
```

`hits` applies one marker to one line, as a whole word at the marker's position.

```voltaic
pub hits : &str -> &Marker -> bool
hits text marker =
  needle = marker.needle.as_str ()
  | marker.position is Position::AtEnd    = text.trim_end ().ends_with needle && mentions text needle
  | marker.position is Position::AtStart  = opens_a_statement text needle
  | marker.position is Position::Anywhere = mentions text needle

pub opens_a_statement : &str -> &str -> bool
opens_a_statement text raw =
  needle = raw.trim ()
  body   = text.trim_start ()
  | !body.starts_with needle =
    return false
  start = needle.len ()
  end   = body.len ()
  start >= end || !is_word_byte (&body[start..start + 1])

pub mentions : &str -> &str -> bool
mentions text raw =
  | !is_word raw =
    return text.contains raw
  needle = raw.trim ()
  mut it = text.match_indices needle
  loop
    Some hit = it.next () else break
    start     = hit.0
    end       = start + needle.len ()
    before_ok = start == 0 || !is_word_byte (&text[start - 1..start])
    after_ok  = end >= text.len () || !is_word_byte (&text[end..end + 1])
    | before_ok && after_ok =
      return true
  false

is_word : &str -> bool
is_word needle = needle.trim ().chars ().all (\c -> c == '_' || char::is_alphanumeric c || c == ' ')

is_word_byte : &str -> bool
is_word_byte held = held.chars ().any (\c -> c == '_' || char::is_alphanumeric c)

is_comment : &str -> bool
is_comment text = text.trim_start ().starts_with "--"
```

A `Tally` counts files by class across a run.

```voltaic
@derive Debug Clone Default
pub data Tally
  pub files    usize
  pub by_class (BTreeMap Class usize)

  pub record : Class -> ()
  record kind =
    files += 1
    counter = (by_class.entry kind).or_insert 0
    *counter += 1
    ()

  pub count : Class -> usize
  count kind = (by_class.get (&kind)).copied ().unwrap_or 0

  pub blocking : usize
  blocking = it.count Class::Manual

pub Tally::new : Self
Tally::new = Tally {
  files = 0,
  by_class = BTreeMap::new (),
}

test "a tail needle must end the line, because `do` introduces a block"
  assert_eq! \-> (classify "held = do\n").findings.len () \-> 1
  assert! \-> (classify "test \"two names do not conflict\"\n").findings.is_empty () \-> "the English word is not the construct"
  assert! \-> (classify "    \"do\" -> Some Do\n").findings.is_empty () \-> "a keyword table names `do` without using it"

test "a tail needle still needs its word boundary"
  assert! \-> (classify "shown = tornado\n").findings.is_empty () \-> "`tornado` ends in `do` and is not a block"

test "a word needle needs a word boundary on both sides"
  assert! \-> mentions "data Fields = Fields" "Fields"
  assert! \-> !mentions "ConstructorFields::Record" "Fields" \-> "a longer identifier is not the construct"
  assert! \-> !mentions "elsewhere = 1" "where" \-> "`elsewhere` is not a `where` group"

test "a punctuation needle cannot have a word boundary, so it matches as a substring"
  assert! \-> mentions "shown = value |> .to_string" "|>"
  assert! \-> mentions "held.await" ".await"

test "a needle at the very start or end of a line still matches"
  assert! \-> mentions "Fields" "Fields"
  assert! \-> mentions "newtype Meters = Meters f64" "newtype "

test "the classifier does not match its own marker table"
  found = classify "  at_end (&mut found) \"do\" \"a block\" Class::Auto\n"
  assert! \-> !found.findings.iter ().any (\f -> f.construct == "a `do` block") \-> "a source file that describes source is the hardest case for text matching, and the tail anchor is what answers it"

test "a refined parameter or a refined data type is a refinement and not a `where` group"
  parameter = classify "head (xs where len > 0) = xs[0]\n"
  assert_eq! \-> parameter.findings[0].construct \-> "a refinement"
  data_type = classify "data Port u16 where it.0 >= 1\n"
  assert_eq! \-> data_type.findings[0].construct \-> "a refinement"
  group = classify "total = a + b\n  where\n    a = 1\n"
  assert_eq! \-> group.findings[0].construct \-> "a `where` group"

test "a file with nothing notable is auto"
  found = classify "twice : u64 -> u64\ntwice n = n + n\n"
  assert_eq! \-> found.kind \-> Class::Auto

test "a pipeline is auto, because the rewrite is mechanical"
  found = classify "shown = value |> .to_string\n"
  assert_eq! \-> found.kind \-> Class::Auto
  assert_eq! \-> (found.of_class Class::Auto).len () \-> 1

test "a nested optional is manual, and doc 86 §5.6 is why"
  found = classify "held : Option<Option<u64>>\n"
  assert_eq! \-> found.kind \-> Class::Manual

test "the worst class in a file is the file's class"
  found = classify "shown = value |> .to_string\nheld : Option<Option<u64>>\n"
  assert_eq! \-> found.kind \-> Class::Manual \-> "one manual construct makes the file manual"
  assert_eq! \-> (found.of_class Class::Auto).len () \-> 1 \-> "the auto finding is still reported"

test "review sits between auto and manual"
  assert! \-> Class::Auto < Class::Review
  assert! \-> Class::Review < Class::Manual

test "a construct inside a comment is not a finding"
  found = classify "-- this names |> and Option<Option<u64>> and neither counts\ntwice : u64 -> u64\ntwice n = n + n\n"
  assert_eq! \-> found.kind \-> Class::Auto \-> "a comment is prose, not code"
  assert! \-> found.findings.is_empty ()

test "a finding carries its line, counting from one"
  found = classify "twice : u64 -> u64\ntwice n = n |> .count\n"
  assert_eq! \-> found.findings[0].line \-> 2

test "a tally counts files per class and names the blocking number"
  mut tally = Tally::new ()
  tally.record Class::Auto
  tally.record Class::Auto
  tally.record Class::Manual
  assert_eq! \-> tally.files \-> 3
  assert_eq! \-> tally.count Class::Auto \-> 2
  assert_eq! \-> tally.count Class::Review \-> 0
  assert_eq! \-> tally.blocking () \-> 1 \-> "doc 89 milestone 17 asks this to reach zero"

test "the code pass does not count a construct named inside a string"
  source = "shown = name.starts_with \"__vlt_\"\nlabel = \"Option<Option<u64>>\"\n"
  assert_eq! \-> (classify source).kind \-> Class::Manual \-> "the text pass is the upper bound"
  assert_eq! \-> (classify_code source).kind \-> Class::Auto \-> "a string is not code"

test "the code pass keeps a nested optional as written and flags it for review"
  found = classify_code "held : Option<Option<u64>>\n"
  assert_eq! \-> found.kind \-> Class::Review
  assert_eq! \-> found.findings[0].construct.as_str () \-> KEPT_AS_WRITTEN

test "the code pass refuses a composition and not a run of closing generics"
  found = classify_code "loud = wrap >>> .to_uppercase\n"
  assert_eq! \-> found.kind \-> Class::Manual
  assert_eq! \-> found.findings[0].construct.as_str () \-> COMPOSITION
  assert_eq! \-> (classify_code "shout = (.to_uppercase) <<< wrap\n").kind \-> Class::Manual
  assert_eq! \-> (classify_code "widths : Vec<Vec<Vec<i32>>> -> usize\n").kind \-> Class::Auto

test "the code pass refuses an if the migration has no spelling for"
  found = classify_code "f n =\n  say (if n > 0\n    1\n  else\n    2)\n"
  assert_eq! \-> found.kind \-> Class::Manual
  assert! \-> found.findings.iter ().any (\f -> f.line == 2 && f.construct == crate::ladder::IN_EXPRESSION)

test "the code pass does not refuse a do block, which 3.0 kept"
  assert_eq! \-> (classify_code "held = do\n").kind \-> Class::Auto

test "the code pass keeps the line numbers of the source"
  found = classify_code "note = \"|>\"\nshown = value |> .to_string\n"
  assert_eq! \-> found.findings.len () \-> 1
  assert_eq! \-> found.findings[0].line \-> 2

test "every marker names a construct, so a report can be read"
  mut it = (markers ()).iter ()
  loop
    Some marker = it.next () else break
    assert! \-> !marker.needle.is_empty ()
    assert! \-> !marker.construct.is_empty ()

test "the marker table covers all three classes"
  mut seen = Vec::new ()
  mut it = (markers ()).iter ()
  loop
    Some marker = it.next () else break
    | !seen.contains (&marker.kind) = seen.push marker.kind
  assert_eq! \-> seen.len () \-> 3 \-> "a table missing a class would report that class as absent"
```
