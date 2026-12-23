# The sink

This file holds `Sink`, the buffer every emitter writes to, and the text helpers around it.

`double_braces` escapes braces for a format string, and `format_template` turns an
interpolated string into a format template and its arguments, inlining a plain name into
the template as `{name}` and passing anything else as an argument. The functions after it
decide which holes can be inlined.

```voltaic
@!voltaic::propagate

import std::fmt::Write

import voltaic_diag::Span

import crate::expr::{chain, emit_expr, receiver, unparen}

pub(crate) double_braces : &str -> String
double_braces literal = (literal.replace '{' "{{{{").replace '}' "}}}}"

test "doubles a brace so it prints as itself"
  assert_eq! \-> double_braces r#""see {this}""# \-> r#""see {{this}}""#

test "leaves a literal with no braces alone"
  assert_eq! \-> double_braces r#""Hello, world!""# \-> r#""Hello, world!""# \-> "plan 01's golden depends on this being unchanged"

test "doubles each brace independently"
  assert_eq! \-> double_braces r"{{" \-> r"{{{{"
  assert_eq! \-> double_braces r"}" \-> r"}}"

test "handles an empty literal"
  assert_eq! \-> double_braces "" \-> ""

pub(crate) format_template : &[StrInterpPart] -> usize -> bool -> (String, Vec String)
format_template parts indent positional =
  mut template = String::new ()
  mut args     = Vec::new ()
  shift =
    | positional = (parts.iter ().filter (\part -> is_computed_hole part indent)).count ()
    | _          = 0
  mut empties : usize = 0
  mut it = parts.into_iter ()
  loop
    Some part = it.next () else break
    | part is StrInterpPart::Text text                                                                                        = template.push_str (&double_braces text)
    | part is StrInterpPart::Interp { expr, spec } && positional && hole_position (unparen expr) is Some at                   =
      slot = at + shift
      | spec is Some s = template.push_str (&format! \-> "{{{slot}:{s}}}")
      | spec is None   = template.push_str (&format! \-> "{{{slot}}}")
    | part is StrInterpPart::Interp { expr, spec } && unparen expr is Expr::Ident placeholder && placeholder.text.is_empty () =
      seat =
        | shift > 0 = (shift + empties).to_string ()
        | _         = String::new ()
      empties += 1
      | spec is Some s = template.push_str (&format! \-> "{{{seat}:{s}}}")
      | spec is None   = template.push_str (&format! \-> "{{{seat}}}")
    | part is StrInterpPart::Interp { expr, spec }                                                                            =
      bare    = unparen expr
      emitted = emit_expr bare indent
      named =
        | bare is Expr::Ident _ = inlinable $ &emitted
        | _                     = false
      shown =
        | named = emitted.clone ()
        | _     = String::new ()
      | spec is Some s = template.push_str (&format! \-> "{{{shown}:{s}}}")
      | spec is None   = template.push_str (&format! \-> "{{{shown}}}")

      | !named = args.push emitted
  (template, args)

pub(crate) hole_position : &Expr -> Option usize
hole_position (Expr::Num { text, .. }) = text.parse ().ok ()
hole_position _ = None

pub(crate) is_empty_hole : &StrInterpPart -> bool
is_empty_hole part =
  | part is StrInterpPart::Interp { expr, .. } && unparen expr is Expr::Ident placeholder = placeholder.text.is_empty ()
  | _                                                                                     = false

pub(crate) is_computed_hole : &StrInterpPart -> usize -> bool
is_computed_hole part indent =
  StrInterpPart::Interp {
    expr,
    ..
  } = part else return false
  bare = unparen expr
  | is_empty_hole part || (hole_position bare).is_some () =
    return false
  | bare is Expr::Ident _                                 =
    return !(inlinable $ &emit_expr bare indent)
  true

pub(crate) inlinable : &str -> bool
inlinable text =
  starts_well = text.chars ().next ().is_some_and (\c -> c.is_alphabetic () || c == '_')
  starts_well && text != "self" && text != "_" && text.chars ().all (\c -> c.is_alphanumeric () || c == '_')

pub(crate) holes : &[Expr] -> Vec usize
holes args =
  mut found : Vec usize = Vec::new ()
  mut it = args.iter ().enumerate ()
  loop
    Some pair = it.next () else break
    is_hole =
      | pair.1 is Expr::Ident i = i.text == "_"
      | _                       = false
    | is_hole = found.push pair.0
  found
```

`emit_inline_comment` writes a trailing comment as `//`. `nest` writes nested loops for a
comprehension, and `pad` and `pad_to` indent.

```voltaic
pub(crate) emit_inline_comment : &mut Sink<'_> -> Option (&Trivia) -> ()
emit_inline_comment out trivia =
  | trivia is Some t && t.kind == TriviaKind::LineComment =
    | t.text.is_empty () = out.push_str " //"
    | _                  =
      _dropped = write! \-> out \-> " // {t.text}"
  ()

pub(crate) nest : &[(&str, &Expr)] -> &[String] -> &str -> usize -> bool -> (String, Vec String)
nest draws guards item base inside =
  head   = draws.split_first ().expect "the caller checked that there is at least one generator"
  first  = head.0
  rest   = head.1
  name   = voltaic_ast::rust_word first.0
  source = first.1
  mv =
    | inside = "move "
    | _      = ""
  | rest.is_empty () =
    last =
      | guards.is_empty () = format! \-> ".map({mv}|{name}| {item})"
      | _                  =
        joined = guards.join " && "
        format! \-> ".filter_map({mv}|{name}| if {joined} {{ Some({item}) }} else {{ None }})"
    return (receiver source base, vec! \-> ".into_iter()".to_string () \-> last)
  inner_base = base + RUST_INDENT * 2
  built      = nest rest guards item inner_base true
  inner      = chain (&built.0) (&built.1) inner_base
  arg =
    | inner.contains '\n' =
      mut text = format! \-> "{mv}|{name}| {{\n"
      pad_to (&mut text) inner_base
      text.push_str (&inner)
      text.push '\n'
      pad_to (&mut text) $ base + RUST_INDENT
      text.push '}'
      text
    | _                   = format! \-> "{mv}|{name}| {inner}"
  flat = format! \-> ".flat_map({arg})"
  (receiver source base, vec! \-> ".into_iter()".to_string () \-> flat)

pub(crate) pad : &mut Sink<'_> -> usize -> ()
pad out n =
  mut it = (0..n).into_iter ()
  loop
    Some _ = it.next () else break
    out.push ' '
  ()

pub(crate) pad_to : &mut String -> usize -> ()
pad_to out n =
  mut it = (0..n).into_iter ()
  loop
    Some _ = it.next () else break
    out.push ' '
  ()
```

`rust_escapes` rewrites a string's escapes into Rust's, `rust_hatch_text` re-indents
inline Rust, and `macro_verbatim` writes a verbatim macro body.

```voltaic
pub(crate) rust_escapes : &str -> String
rust_escapes raw =
  mut out   = String::with_capacity $ raw.len ()
  mut chars = raw.chars ()
  loop
    Some ch = chars.next () else break
    | ch != '\\' =
      out.push ch
      continue

    | chars.next () is Some '#'   = out.push '#'
    | chars.next () is Some other =
      out.push '\\'
      out.push other
    | chars.next () is None       = out.push '\\'
  out

test "translates the one escape rust lacks"
  assert_eq! \-> rust_escapes r#""a\#{b""# \-> r#""a#{b""#

test "leaves every shared escape alone"
  mut it = [r"\n", r"\t", r"\r", r"\0", r#"\""#, r"\'", r"\x41", r"\u{1F600}"].into_iter ()
  loop
    Some escape = it.next () else break
    assert_eq! \-> rust_escapes escape \-> escape \-> "{escape} should be untouched"

test "does not mistake an escaped backslash for an escaped hash"
  assert_eq! \-> rust_escapes r"a\\#b" \-> r"a\\#b"
  assert_eq! \-> rust_escapes r"a\\\#b" \-> r"a\\#b"

test "leaves text with no escapes alone"
  assert_eq! \-> rust_escapes "hello world" \-> "hello world"
  assert_eq! \-> rust_escapes "" \-> ""

test "survives a trailing backslash"
  assert_eq! \-> rust_escapes r"a\" \-> r"a\"

pub(crate) rust_hatch_text : &str -> usize -> String
rust_hatch_text code indent =
  padding = " ".repeat (indent + RUST_INDENT)
  mut out = String::new ()
  mut it = code.lines ().enumerate ()
  loop
    Some pair = it.next () else break
    i    = pair.0
    text = pair.1
    | i > 0 =
      out.push '\n'
      | !text.trim ().is_empty () = out.push_str (&padding)
    out.push_str text
  out

pub(crate) macro_verbatim : &str -> char -> &str -> bool -> usize -> usize -> String
macro_verbatim name open body indented at indent =
  close =
    | open is '(' = ')'
    | open is '[' = ']'
    | _           = '}'
  mut out =
    | open == '{' = format! \-> "{name}! {{"
    | _           = format! \-> "{name}!{open}"
  | indented =
    mut it = body.lines ().enumerate ()
    loop
      Some pair = it.next () else break
      out.push '\n'
      | !pair.1.trim ().is_empty () =
        out.push_str (&line_origin at (pair.0 + 1))
        pad_to (&mut out) $ indent + RUST_INDENT
        out.push_str (pair.1.trim_end ())
    out.push '\n'
    pad_to (&mut out) indent
    out.push close
    return out
  rows : Vec (&str) = (body.split '\n').collect ()
  last = rows.len () - 1
  mut common = usize::MAX
  mut it = rows.iter ().enumerate ()
  loop
    Some pair = it.next () else break
    | pair.0 > 0 && (pair.0 == last || !pair.1.trim ().is_empty ()) =
      common := (pair.1.len () - (pair.1.trim_start_matches ' ').len ()).min common
  mut it = rows.iter ().enumerate ()
  loop
    Some pair = it.next () else break
    | pair.0 == 0 =
      | last == 0 = out.push_str pair.1
      | _         = out.push_str (pair.1.trim_end ())
      continue
    out.push '\n'
    text = pair.1.trim ()
    | text.is_empty () && pair.0 != last =
      continue
    out.push_str (&line_origin at pair.0)
    width = pair.1.len () - (pair.1.trim_start_matches ' ').len ()
    pad_to (&mut out) $ indent + width - common.min width
    out.push_str text
  out.push close
  out

test "a one-line body keeps its bracket and its spacing"
  braced = macro_verbatim "rsx" '{' " div {{}} " false 0 0
  wanted = "rsx! {{ div {{}} }}".to_string ()
  assert_eq! \-> braced \-> wanted
  assert_eq! \-> macro_verbatim "vec" '[' "1, 2" false 0 0 \-> "vec![1, 2]"
  assert_eq! \-> macro_verbatim "m" '(' "a" false 0 0 \-> "m!(a)"
```

A piece of text built away from the sink, such as a block written into a `String`, cannot
record origins as it goes. It carries them inline instead, between `LINE_ORIGIN` and
`LINE_ORIGIN_END`, as a source offset and a count of line breaks; `line_origin` writes the
marker and `resolve_origin` reads it back, and the sink strips the markers as it takes the
text in.

```voltaic
pub(crate) const LINE_ORIGIN : char = '\u{E000}'
pub(crate) const LINE_ORIGIN_END : char = '\u{E001}'

pub(crate) line_origin : usize -> usize -> String
line_origin at breaks = format! \-> "{LINE_ORIGIN}{at}:{breaks}{LINE_ORIGIN_END}"

pub(crate) resolve_origin : &str -> &str -> Option usize
resolve_origin source marker =
  parts : Vec (&str) = (marker.split ':').collect ()
  first = parts.first ()
  second = parts.get 1
  at : usize = first.parse ().ok ()
  breaks : usize = second.parse ().ok ()
  bytes = source.as_bytes ()
  mut pos = at
  mut seen = 0
  loop
    | !(seen < breaks && pos < bytes.len ()) =
      break

    | bytes[pos] == b'\n' =
      seen += 1
    pos += 1
  loop
    | !(pos < bytes.len () && bytes[pos] == b' ') =
      break
    pos += 1
  | seen < breaks =
    return None
  Some pos

test "a body line resolves to its first non-space"
  assert_eq! \-> resolve_origin "x {{ a\n    b\n}}" "2:1" \-> Some 10
  assert_eq! \-> resolve_origin "x {{ a\n    b\n}}" "2:2" \-> Some 12
  assert_eq! \-> resolve_origin "x {{ a" "2:1" \-> None

pub(crate) const RUST_INDENT : usize = 4
```

`Sink` holds the output, the source text, the span currently being emitted, and one origin
per generated line. `mark` and `unmark` set the current span, and every line written while
a span is set records where in the `.vlt` it came from; a line written with no span is
synthetic. `write_text` is where text arrives, taking line origins out of the text as it
goes, and `finish` turns the origins into the [`SourceMap`](../../voltaic-diag/vlt/source.vlt.md).
`Sink` also implements `std::fmt::Write`.

```voltaic
pub(crate) data Sink
  out     String
  source  &'a str
  current (Option Span)
  origins (Vec (Option Origin))
  nested  bool
  pinned  (Option usize)

  pub(crate) mark : Span -> ()
  mark span =
    current := Some span
    ()

  pub(crate) unmark : ()
  unmark =
    current := None
    ()

  pub(crate) push : char -> ()
  push ch =
    it.write_text (&ch.to_string ())
    ()

  pub(crate) push_str : &str -> ()
  push_str s =
    it.write_text s
    ()

  pub(crate) pop : &mut Self -> Option char
  pop =
    ch = ~out.pop ()
    | ch == Some '\n' = ~origins.pop ()
    ch

  pub(crate) len : usize
  len = out.len ()

  pub(crate) text_from : usize -> String
  text_from at = out[at..it.out.len ()].to_string ()

  pub(crate) source_text : Span -> String
  source_text span =
    | span.1 > source.len () || span.0 > span.1 =
      return String::new ()
    source[span.0..span.1].to_string ()

  pub(crate) insert_line : &mut Self -> usize -> &str -> ()
  insert_line at text =
    line = (out[0..at].matches '\n').count ()
    out.insert_str at (&format! \-> "{text}\n")
    | line <= origins.len () = origins.insert line None
    ()

  pub(crate) ends_with : &str -> bool
  ends_with s = out.ends_with s

  pub(crate) is_empty : bool
  is_empty = out.is_empty ()

  pub(crate) finish : mut Self -> &str -> (String, SourceMap)
  finish source_path =
    | !out.is_empty () && !out.ends_with '\n' = it.close_line ()
    (out, SourceMap::new source_path origins)

  close_line =
    origin =
      | pinned.take () is Some at = it.origin_of (at, at)
      | pinned.take () is None    = current.and_then (\span -> it.origin_of span)
    origins.push origin
    ()

  origin_of : Span -> Option Origin
  origin_of span =
    | span.0 > source.len () =
      return None
    before   = &source[0..span.0]
    src_line = (before.matches '\n').count () + 1
    src_col  = (before.rsplit '\n').next ().map_or 1 (\l -> l.chars ().count () + 1)
    Some (Origin {
      span,
      src_line,
      src_col,
      gen_col = it.gen_col_of_current_line (),
    })

  gen_col_of_current_line : usize
  gen_col_of_current_line =
    line_start = (out.rfind '\n').map_or 0 (+ 1)
    n          = out.len ()
    text       = &out[line_start..n]
    trimmed    = text.trim_start ()
    | trimmed.is_empty () =
      return text.chars ().count () + 1
    text.chars ().count () - trimmed.chars ().count () + 1

  take_origin : &str -> ()
  take_origin part =
    mut rest = part
    loop
      Some open = rest.find LINE_ORIGIN else break
      out.push_str (&rest[0..open])
      after = &rest[open + LINE_ORIGIN.len_utf8 ()..rest.len ()]
      close = (after.find LINE_ORIGIN_END).unwrap_or 0
      pinned := resolve_origin source $ &after[0..close]
      rest := &after[close + LINE_ORIGIN_END.len_utf8 ()..after.len ()]
    out.push_str rest
    ()

  write_text : &mut Self -> &str -> ()
  write_text s =
    mut each = s.split_inclusive '\n'
    loop
      Some part = each.next () else break
      | !nested && part.contains LINE_ORIGIN = it.take_origin part
      | _                                         = out.push_str part
      | part.ends_with '\n' =
        out.pop ()
        it.close_line ()
        out.push '\n'
    ()
```

`Sink::new` starts an empty sink over a source, and `Sink::nested` one whose text will be
taken into another.

```voltaic
pub(crate) Sink::new : &'a str -> Self
Sink::new source = Sink {
  out = String::new (),
  source,
  current = None,
  origins = Vec::new (),
  nested = false,
  pinned = None,
}

pub(crate) Sink::nested : &'a str -> Self
Sink::nested source = Sink {
  out = String::new (),
  source,
  current = None,
  origins = Vec::new (),
  nested = true,
  pinned = None,
}

instance Write (Sink '_)
  write_str : &mut Self -> &str -> std::fmt::Result
  write_str it s =
    it.write_text s
    Ok ()

test "attributes a line to the current mark"
  source = "main : ()\nmain =\n  println! \\-> \"#{{1}}\"\n"
  assert_eq! \-> &source[19..38] \-> r##"println! \-> "#{1}""## \-> "the premise of this test"
  mut sink = Sink::new source
  sink.mark (0, 16)
  sink.push_str "fn main() {{\n"
  sink.mark (19, 38)
  sink.push_str "    println!();\n"
  sink.unmark ()
  sink.push_str "}}\n"
  finished = sink.finish "a.vlt"
  expected = String::from "fn main() {{\n    println!();\n}}\n"
  assert_eq! \-> finished.0 \-> expected
  assert_eq! \-> finished.1.len () \-> 3
  assert_eq! \-> finished.1.resolve 1 1 \-> Some (1, 1)
  assert_eq! \-> finished.1.resolve 2 5 \-> Some (3, 3) \-> "content column aligns"
  assert_eq! \-> finished.1.resolve 3 1 \-> None \-> "the closing brace is synthetic"

test "carries a mark across lines"
  mut sink = Sink::new "a\nb\n"
  sink.mark (0, 1)
  sink.push_str "one\ntwo\nthree\n"
  finished = sink.finish "a.vlt"
  assert_eq! \-> finished.1.len () \-> 3
  mut it = (1..=3).into_iter ()
  loop
    Some line = it.next () else break
    assert_eq! \-> finished.1.resolve line 1 \-> Some (1, 1) \-> "line {line}"

test "counts a final line without a newline"
  mut sink = Sink::new "a\n"
  sink.mark (0, 1)
  sink.push_str "x"
  finished = sink.finish "a.vlt"
  assert_eq! \-> finished.0 \-> "x"
  assert_eq! \-> finished.1.len () \-> 1

test "write macro records the same way"
  mut sink = Sink::new "ab\n"
  sink.mark (0, 2)
  _dropped = writeln! \-> sink \-> "hello"
  finished = sink.finish "a.vlt"
  assert_eq! \-> finished.0 \-> "hello\n"
  assert_eq! \-> finished.1.len () \-> 1

test "pop removes the line it removes"
  mut sink = Sink::new "a\n"
  sink.mark (0, 1)
  sink.push_str "one\n\n"
  assert_eq! \-> sink.pop () \-> Some '\n'
  finished = sink.finish "a.vlt"
  assert_eq! \-> finished.0 \-> "one\n"
  assert_eq! \-> finished.1.len () \-> 1
```

`emit_trivia` writes the comments and attributes above an item: doc comments as `///` and
`//!`, line comments as `//`, fenced comments as `/* */`, and attributes as `#[…]` and
`#![…]`.
`emit_trailing_trivia` writes the comments after the last item, and `line` writes one
indented line.

```voltaic
pub(crate) emit_trivia : &mut Sink<'_> -> &[Trivia] -> usize -> ()
emit_trivia out trivia indent =
  saved = out.current
  mut it = trivia.into_iter ()
  loop
    Some t = it.next () else break
    is_attribute =
      | t.kind is TriviaKind::Attribute = true
      | _                               = false
    | is_attribute && (Lint::from_allow_attribute $ t.text.trim ()).is_some () =
      continue

    | (t.kind == TriviaKind::Attribute || t.kind == TriviaKind::InnerAttribute) && t.text.trim () == "voltaic::propagate" =
      continue

    | t.is_opaque () || t.is_lazy () || t.is_lazy_import () || t.is_refine_hook () || t.is_checked_contract () =
      continue

    | t.kind is TriviaKind::BlankLines = out.unmark ()
    | _                                = out.mark t.span

    | t.kind is TriviaKind::LineComment                                       = line out indent "//" $ &t.text
    | t.kind is TriviaKind::DocComment                                        = line out indent "///" $ &t.text
    | t.kind is TriviaKind::InnerDocComment                                   = line out indent "//!" $ &t.text
    | t.kind is TriviaKind::FencedComment                                     =
      pad out indent
      _dropped = writeln! \-> out \-> "/* {t.text} */"
    | t.kind is TriviaKind::Attribute && t.text.trim () == "linear"           =
      pad out indent
      _dropped = writeln! \-> out \-> "\#[must_use]"
    | t.kind is TriviaKind::Attribute && t.text.trim () == "voltaic::measure" =
      pad out indent
      _dropped = writeln! \-> out \-> "\#[allow(dead_code)]"
    | t.kind is TriviaKind::Attribute                                         =
      pad out indent
      _dropped = writeln! \-> out \-> "\#[{t.text}]"
    | t.kind is TriviaKind::InnerAttribute                                    =
      pad out indent
      _dropped = writeln! \-> out \-> "\#![{t.text}]"
    | t.kind is TriviaKind::BlankLines                                        =
      | !out.is_empty () && !out.ends_with "{{\n" && !out.ends_with "\n\n" = out.push '\n'
  | saved is Some span = out.mark span
  | saved is None      = out.unmark ()
  ()

pub(crate) emit_trailing_trivia : &mut Sink<'_> -> &[Trivia] -> ()
emit_trailing_trivia out trivia =
  mut kept : Vec Trivia = Vec::new ()
  mut it = trivia.into_iter ()
  loop
    Some t = it.next () else break
    | t.kind is TriviaKind::DocComment = kept.push (Trivia {
      kind = TriviaKind::LineComment,
      ...t.clone ()
    })
    | _                                = kept.push (t.clone ())
  emit_trivia out (&kept) 0
  ()

pub(crate) line : &mut Sink<'_> -> usize -> &str -> &str -> ()
line out indent marker text =
  pad out indent
  | text.is_empty () =
    out.push_str marker
    out.push '\n'
  | _                =
    _dropped = writeln! \-> out \-> "{marker} {text}"
  ()
```
