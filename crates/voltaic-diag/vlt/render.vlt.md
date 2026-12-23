# Rendering

This file turns diagnostics into the text a terminal shows. `render` prints each one either
as plain text, a fixed rustc-like format that the UI tests compare byte for byte, or
graphically through `miette`, and joins them with a newline. Both paths start from the
same line and column arithmetic, `line_col`, which counts lines from 1 and columns in
characters, also from 1.

```voltaic
import std::error::Error
import std::fmt::{Debug, Display, Formatter, Result, Write}

import miette::Diagnostic as MietteDiagnostic

import crate::diagnostic::Diagnostic

pub render : &[Diagnostic] -> bool -> String
render diagnostics plain =
  parts : Vec String =
    | plain = (diagnostics.iter ().map plain_one).collect ()
    | _     = (diagnostics.iter ().map graphical_one).collect ()
  parts.join "\n"
```

`anchor_span` moves a span that starts at or past the end of the source onto the last
character, so a diagnostic about a missing token at end of file still has something to
point at.

```voltaic
anchor_span : &str -> Span -> Span
anchor_span source span =
  | span.0 < source.len () =
    return span
  trimmed = source.trim_end_matches (['\n', '\r'])
  | trimmed.char_indices ().next_back () is Some pair =
    i = pair.0
    c = pair.1
    (i, i + c.len_utf8 ())
  | trimmed.char_indices ().next_back () is None      = span
```

`clamped_width` is how many carets to draw: the width of the span in characters, cut so
the carets stop at the end of the line rather than running past it. `caret_width` is the
uncut width, at least one.

```voltaic
clamped_width source span column =
  wanted = caret_width source span
  at     = line_col source span.0
  | source.lines ().nth (at.0 - 1) is Some text =
    width = text.chars ().count () + 1
    | column >= width =
      return 1
    remaining = width - column
    | wanted > remaining =
      return remaining
  wanted

caret_width : &str -> Span -> usize
caret_width source span = (source.get (span.0..span.1)).map_or 1 (\text -> text.chars ().count ().max 1)
```

`line_col` turns a byte offset into a 1-based line and character column. An offset past the
end is clamped to the end.

```voltaic
pub line_col : &str -> usize -> (usize, usize)
line_col source offset =
  clamped = offset.min (source.len ())
  before  = &source[0..clamped]
  line    = (before.matches '\n').count () + 1
  col     = (before.rsplit '\n').next ().map_or 1 (\l -> l.chars ().count () + 1)
  (line, col)
```

`snippet_line` finds the line to quote under a diagnostic. When the line it points at is
empty, it walks up to the nearest non-empty line and points just past its end, which is
where an unterminated construct was left open.

```voltaic
snippet_line : &str -> usize -> usize -> Option (usize, &str, usize)
snippet_line source line col =
  text = (source.lines ().nth (line - 1)).unwrap_or ""
  | !text.is_empty () =
    return Some (line, text, col)
  mut n = line
  loop
    | !(n > 1) =
      break
    n -= 1
    above = (source.lines ().nth (n - 1))?
    | !above.is_empty () =
      return Some (n, above, above.chars ().count () + 1)
  None
```

`plain_one` writes the plain form: a `level[code]: message` header, a `-->` line with path,
line and column, the quoted line with carets under the span, the same for every related
span with its label after the carets, then the notes and the help as `=` lines. Tabs in a
quoted line are shown as spaces so the carets stay aligned.

```voltaic
plain_one : &Diagnostic -> String
plain_one d =
  at   = line_col (&d.source) d.span.0
  line = at.0
  col  = at.1
  level =
    | d.severity is Severity::Error   = "error"
    | d.severity is Severity::Warning = "warning"
  mut out = format! \-> "{level}[{(.text d.code)}]: {d.message}\n"
  _       = writeln! \-> out \-> "  --> {d.path}:{line}:{col}"
  | snippet_line (&d.source) line col is Some found =
    shown  = found.0
    text   = found.1
    caret  = found.2
    gutter = " ".repeat (shown.to_string ().len ())
    _      = writeln! \-> out \-> "{gutter} |"
    _      = writeln! \-> out \-> "{shown} | {(.replace '\t' " " text)}"
    pad    = " ".repeat (caret - 1)
    carets = "^".repeat (clamped_width (&d.source) d.span caret)
    _      = writeln! \-> out \-> "{gutter} | {pad}{carets}"
  mut it = d.related.iter ()
  loop
    Some other = it.next () else break
    where_other = other.0
    at_other    = line_col (&d.source) where_other.0
    _           = writeln! \-> out \-> "  --> {d.path}:{at_other.0}:{at_other.1}"
    | snippet_line (&d.source) at_other.0 at_other.1 is Some found =
      shown  = found.0
      text   = found.1
      caret  = found.2
      gutter = " ".repeat (shown.to_string ().len ())
      _      = writeln! \-> out \-> "{gutter} |"
      _      = writeln! \-> out \-> "{shown} | {(.replace '\t' " " text)}"
      pad    = " ".repeat (caret - 1)
      carets = "^".repeat (clamped_width (&d.source) where_other caret)
      _      = writeln! \-> out \-> "{gutter} | {pad}{carets} {other.1}"
  mut it = d.notes.iter ()
  loop
    Some note = it.next () else break
    _ = writeln! \-> out \-> "  = {note}"
  | &d.help is Some help =
    _ = writeln! \-> out \-> "  = help: {help}"
  out
```

`explained` folds the notes and the help into the single help text `miette` shows, or
nothing when there are neither.

```voltaic
explained : &Diagnostic -> Option String
explained d =
  mut lines = d.notes.clone ()
  | &d.help is Some help = lines.push (help.clone ())

  | lines.is_empty () =
    return None
  Some $ lines.join "\n"
```

`graphical_one` renders through `miette` by wrapping the diagnostic in a `Reportable`.

```voltaic
graphical_one : &Diagnostic -> String
graphical_one d = format! \-> "{(miette::Report::new (Reportable::new d)) | ?}"
```

`Reportable` is the shape `miette` wants: the message, the code as text, the folded help,
the anchored span, and the source as a named source. The instances below give `miette` the
code, severity, help, source and one labelled span.

```voltaic
data Reportable
  message  String
  code     String
  help     (Option String)
  span     (usize, usize)
  source   (miette::NamedSource String)
  severity Severity

Reportable::new : &Diagnostic -> Self
Reportable::new d = Reportable {
  message = d.message.clone (),
  code = d.code.text (),
  help = explained d,
  span = anchor_span (&d.source) d.span,
  source = (miette::NamedSource::new (&d.path) (d.source.clone ())).with_language "Rust",
  severity = d.severity,
}

instance Display Reportable
  fmt : &Self -> &mut Formatter<'_> -> Result
  fmt it f = write! \-> f \-> "{it.message}"

instance Debug Reportable
  fmt : &Self -> &mut Formatter<'_> -> Result
  fmt it f = write! \-> f \-> "{it.message}"

instance Error Reportable

instance MietteDiagnostic Reportable
  code : &Self -> Option (Box (dyn Display + '_))
  code it = Some $ Box::new $ &it.code

  severity : &Self -> Option miette::Severity
  severity it = Some $ it.severity.to_miette ()

  help : &Self -> Option (Box (dyn Display + '_))
  help it = it.help.as_ref ().map (\h -> Box::new h : Box (dyn Display))

  source_code : &Self -> Option (&dyn miette::SourceCode)
  source_code it = Some $ &it.source

  labels : &Self -> Option<Box<dyn Iterator<Item = miette::LabeledSpan> + '_>>
  labels it =
    len = (it.span.1.saturating_sub it.span.0).max 1
    Some $ Box::new $ std::iter::once $ miette::LabeledSpan::new (Some $ "here".to_string ()) it.span.0 len

test "leaves a span inside the text alone"
  assert_eq! \-> anchor_span "abc\n" (1, 2) \-> (1, 2)

test "walks back past a trailing newline"
  src = "ab\n"
  assert_eq! \-> anchor_span src (3, 3) \-> (1, 2)
  assert_eq! \-> &src[1..2] \-> "b" \-> "the anchored span covers the last character"

test "respects character boundaries"
  src = "é\n"
  assert_eq! \-> anchor_span src (3, 3) \-> (0, 2)
  assert_eq! \-> &src[0..2] \-> "é"

test "anchors nothing in an empty source"
  assert_eq! \-> anchor_span "" (0, 0) \-> (0, 0)
  assert_eq! \-> anchor_span "\n\n" (2, 2) \-> (2, 2)

test "counts characters not bytes"
  assert_eq! \-> caret_width "1 § 2" (2, 4) \-> 1

test "spans several characters"
  assert_eq! \-> caret_width "print 0x" (6, 8) \-> 2

test "always draws at least one"
  assert_eq! \-> caret_width "abc" (1, 1) \-> 1

test "survives a span outside the source"
  assert_eq! \-> caret_width "ab" (5, 9) \-> 1

test "survives a span off a character boundary"
  assert_eq! \-> caret_width "é" (1, 2) \-> 1

test "resolves a byte offset"
  src = "main : ()\nmain =\n  println 1\n"
  assert_eq! \-> line_col src 0 \-> (1, 1)
  assert_eq! \-> &src[19..20] \-> "p"
  assert_eq! \-> line_col src 19 \-> (3, 3)

test "counts columns in characters not bytes"
  assert_eq! \-> line_col "é x" 3 \-> (1, 3)

test "clamps past the end"
  assert_eq! \-> line_col "ab" 99 \-> (1, 3)

test "keeps a line that has text"
  src = "main : ()\nmain =\n  println 1\n"
  assert_eq! \-> snippet_line src 3 3 \-> Some (3, "  println 1", 3)

test "backs up from the phantom line after a trailing newline"
  src = "main : ()\nmain =\n  println 1\n"
  assert_eq! \-> snippet_line src 4 1 \-> Some (3, "  println 1", 12)

test "skips blank lines on the way up"
  src = "x\n\n\n"
  assert_eq! \-> snippet_line src 4 1 \-> Some (1, "x", 2)

test "gives up on an empty source"
  assert_eq! \-> snippet_line "" 1 1 \-> None
```
