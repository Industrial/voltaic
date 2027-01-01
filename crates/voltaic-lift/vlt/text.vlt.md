# Source text and what was kept

A `Hatch` is one place kept as Rust: its line and column, what was kept, and why.
`hatch_at` builds one from a span. `slice` and `spanned` read source text, and `dedented`
removes the indentation a block of text shares.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Hatch
  pub line   usize
  pub column usize
  pub what   String
  pub reason String

pub hatch_at : proc_macro2.Span -> &str -> &str -> Hatch
hatch_at span what reason =
  start = span.start!
  Hatch
    line: start.line
    column: start.column + 1
    what: what.to_string!
    reason: reason.to_string!

pub slice : &str -> usize -> usize -> String
slice source from to = ((source.get (from..to)).unwrap_or "").to_string!

pub spanned : &str -> proc_macro2.Span -> String
spanned source span =
  range = span.byte_range!
  pad   = " ".repeat (span.start!.column)
  format "{pad}{(slice source range.start range.end)}"

pub dedented : &str -> Vec String
dedented text =
  lines : Vec (&str) = text.lines!.collect!
  least = usize.MAX
  it = lines.iter!
  loop
    Some line = it.next! else break
    | not line.trim!.is_empty! =
      lead = line.len! - line.trim_start!.len!
      | lead < least =
        least = lead

  out : Vec String = Vec.new!
  each = lines.iter!
  loop
    Some line = each.next! else break
    | line.trim!.is_empty! = out.push String.new!
    | _                    =
      kept = (line.get (least..line.len!)).unwrap_or line
      out.push (kept.trim_end!.to_string!)
  out
```

`item_hatch` wraps an item's text as a top-level `rust` block and `expr_hatch` an
expression's as an inline one. `has_comment`, `gap_comments` and `gap_is_plain` read the
comments between items, and `shorten` cuts a long text for a message.

```voltaic
pub item_hatch : &str -> String
item_hatch text = expr_hatch text 0

pub expr_hatch : &str -> usize -> String
expr_hatch text indent =
  pad = " ".repeat (indent + 2)
  out = format "{(" ".repeat indent)}rust"
  it = (dedented text).into_iter!
  loop
    Some line = it.next! else break
    out.push '\n'
    | not line.is_empty! =
      out.push_str (&pad)
      out.push_str (&line)
  out

pub has_comment : &str -> bool
has_comment text = 'done
  chars : Vec char = text.chars!.collect!
  count = chars.len!
  i = 0
  quoted = false
  loop
    | i >= count = break
    c = chars[i]
    | quoted and c == '\\' =
      i += 2
      ()
    | _                    =
      | c == '"'                                                                                     =
        quoted = not quoted
      | not quoted and c == '/' and i + 1 < count and (chars[i + 1] == '/' or chars[i + 1] == '*')   =
        break 'done true
      | not quoted and c == '\'' and i + 2 < count and chars[i + 2] == '\''                          =
        i += 2
      | not quoted and c == '\'' and i + 3 < count and chars[i + 1] == '\\' and chars[i + 3] == '\'' =
        i += 3
      i += 1
  false

pub gap_comments : &str -> usize -> Vec String
gap_comments text indent =
  pad = " ".repeat indent
  out : Vec String = Vec.new!
  it = text.lines!
  loop
    Some line = it.next! else break
    held = line.trim!
    | held.starts_with "//" and not held.starts_with "///" and not held.starts_with "//!" =
      body = (held.get (2..held.len!)).unwrap_or ""
      out.push (format "{pad}--{body}")
  out

pub gap_is_plain : &str -> bool
gap_is_plain text = 'done
  it = text.lines!
  loop
    Some line = it.next! else break
    held = line.trim!
    | not held.is_empty! and not (held.starts_with "//" and not held.starts_with "///" and not held.starts_with "//!") = break 'done false
  true

pub shorten : &impl std.fmt.Display -> String
shorten shown =
  text = shown.to_string!
  | text.chars!.count! <= 48 = text
  | _                        =
    head : String = (text.chars!.take 45).collect!
    format "{head}…"
```

`Forced` is what the round trip has learned so far: whether idiomatic output was asked
for, the statements whose rewrite was withdrawn, the ranges written plainly, the items
kept as Rust because their lifted form did not build or built differently, and the trait
`impl`s kept apart from their type as a top-level `instance` because their class block under
it did not. `kept_reason`, `idiom_at`, `respell_at`, `plain_range` and `escalate` read and
extend it, one step at a time. `respell_at` is where a statement may be respelled in either
mode, which is a formatting macro written as Voltaic 4 calls one; `escalate` withdraws that
first, so a statement whose respelling does not build to the same Rust keeps the macro as
written before it is kept as Rust.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Forced
  pub idiomatic bool
  pub literal   (Vec usize)
  pub plain     (Vec (usize, usize))
  pub differ    (Vec usize)
  pub broken    (Vec usize)
  pub apart     (Vec usize)

pub kept_reason : &Forced -> usize -> Option (&'static str)
kept_reason forced start =
  | forced.broken.contains (&start) = Some "its lifted form does not build"
  | forced.differ.contains (&start) = Some "its lifted form does not build to the same Rust"
  | _                               = None

pub idiom_at : &Forced -> usize -> bool
idiom_at forced start = forced.idiomatic and respell_at forced start

pub respell_at : &Forced -> usize -> bool
respell_at forced start = not forced.literal.contains (&start) and not forced.plain.iter!.any (r -> r.0 <= start and start < r.1) and (kept_reason forced start).is_none!

pub plain_range : &mut Forced -> usize -> usize -> bool
plain_range forced from to =
  | not forced.idiomatic or forced.plain.contains (&(from, to)) = false
  | _                                                           =
    forced.plain.push (from, to)
    true

pub escalate : &mut Forced -> usize -> bool -> bool
escalate forced start broken =
  | not forced.literal.contains (&start) =
    forced.literal.push start
    true
  | (kept_reason forced start).is_some!  = false
  | broken                               =
    forced.broken.push start
    true
  | _                                    =
    forced.differ.push start
    true
```

A rewritten line is marked with `MARK` and the source offset of its statement, so a build
error on that line can be traced back. `mark` adds the marks and `unmark` removes them,
returning the clean text and where each marked line landed.

```voltaic
pub MARK : char = '\x01'

pub mark : Vec String -> usize -> Vec String
mark lines start = (lines.into_iter!.map (line -> format "{line}{MARK}{start}{MARK}")).collect!

pub unmark : &[String] -> usize -> (String, Vec (usize, usize, usize))
unmark lines base =
  out = String.new!
  marks : Vec (usize, usize, usize) = Vec.new!
  it = lines.iter!.enumerate!
  loop
    Some pair = it.next! else break
    | pair.0 > 0 = out.push '\n'

    parts : Vec (&str) = (pair.1.split MARK).collect!
    from = base + out.len!
    out.push_str (parts.first!.copied!.unwrap_or "")
    to = base + out.len!
    rest = parts.iter!.skip 1
    loop
      Some part = rest.next! else break
      parsed : Result usize std.num.ParseIntError = part.parse!
      | parsed is Ok start = marks.push (from, to, start)

  (out, marks)
```

`one_line` joins a text onto one line, `rename_word` replaces a whole word, and `RESERVED`
is the message for a name with the generated `__vlt_` prefix.

```voltaic
pub one_line : &str -> String
one_line text =
  words : Vec (&str) = text.split_whitespace!.collect!
  words.join " "

pub rename_word : &str -> &str -> &str -> String
rename_word text from to =
  out      = String.new!
  mut word = String.new!
  mut it   = text.chars!
  loop
    next = it.next!
    | next is Some c and (c.is_alphanumeric! or c == '_' or c == ':' or c == '\'') =
      word.push c
      ()
    | _                                                                            =
      | word == from = out.push_str to
      | _            = out.push_str (&word)
      word.clear!
      Some c = next else break
      out.push c
  out

pub RESERVED : &str = "a name beginning `__vlt_` is reserved for the names the compiler generates"
```
