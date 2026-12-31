# rustc's messages, in the source

rustc reports against the generated Rust. `remap` takes one of its messages and the
source map and produces a diagnostic against the `.vlt`, at the token the message is
about. [doc 12, Rustc Remapping](<../../../docs/12 - 07 - Rustc Remapping.md>) is the design and [doc 136, What Sig Claims](<../../../docs/136 - What Sig Claims.md>) covers what a message may claim.

`remap` looks up the message's line in the map. With an origin, it refines the column
and narrows the span to a token of the source line, and attaches a note or a hint when
the place is inside a macro body or the message is about a field. With no origin, the
line is one Voltaic generated, and the diagnostic points into the generated file and
says so.

```voltaic
import voltaic_diag.Span

pub remap : &RustcMessage -> &SourceMap -> &str -> &str -> &str -> &str -> Diagnostic
remap message map vlt_path vlt_source vrs_path vrs_source =
  code     = code_of message
  severity = severity_of message

  | map.origin message.line is Some origin =
    shifted = refine_col vrs_source message.line message.col vlt_source origin.src_line $ origin.map_col message.col
    at      = narrow origin.span vlt_source origin.src_line shifted
    Diagnostic
      code: code
      severity: severity
      message: message.message.clone!
      span: at
      related: Vec.new!
      notes: macro_body_note vlt_source at
      help: (field_hint message vlt_source at).or_else (-> macro_hint message vlt_source at)
      path: vlt_path.to_string!
      source: vlt_source.to_string!
  | map.origin message.line is None        =
    offset = generated_offset vrs_source message.line message.col
    note   = format "this is on a line Voltaic generated, so it has no place in your source; see {vrs_path}:{message.line}:{message.col}"
    Diagnostic
      code: code
      severity: severity
      message: message.message.clone!
      span: (offset, offset + 1)
      related: Vec.new!
      notes: Vec.new!
      help: Some note
      path: vrs_path.to_string!
      source: vrs_source.to_string!
```

rustc's code is kept as a foreign code and its level becomes the severity.
`field_hint` and `macro_hint` word the two hints.

```voltaic
code_of : &RustcMessage -> DiagnosticCode
code_of message = DiagnosticCode.Foreign $ .unwrap_or_else (-> message.level.clone!) $ message.code.clone!

severity_of : &RustcMessage -> voltaic_diag.Severity
severity_of message =
  | message.level == "warning" = voltaic_diag.Severity.Warning
  | _                          = voltaic_diag.Severity.Error

field_hint : &RustcMessage -> &str -> Span -> Option String
field_hint message vlt_source at =
  code = message.code.clone!.unwrap_or_default!
  | code != "E0615" and code != "E0616" = None
  | _                                   =
    opened = message.message.find '`'
    rest   = &message.message[opened + 1..message.message.len!]
    closed = rest.find '`'
    name   = &rest[0..closed]
    before = &vlt_source[0..at.0]
    | not before.ends_with '.' = None
    | _                        =
      receiver : String = (before[0..before.len! - 1].chars!.rev!.take_while (c -> c.is_alphanumeric! or *c == '_')).collect!
      shown : String    = receiver.chars!.rev!.collect!
      owner =
        | shown.is_empty! = "xs".to_string!
        | _               = shown
      | code == "E0615" = Some $ format "`{name}` is a method, not a field: call it, `{owner}.{name} ()`"
      Some $ format "if `{name}` is a method, call it: `{owner}.{name} ()`; a method is never read like a field"

macro_body_note : &str -> Span -> Vec String
macro_body_note vlt_source at =
  | not vlt_source.contains '!' = Vec.new!
  | _                           =
    | (voltaic_lexer.lex vlt_source).map (lexed -> voltaic_parser.contextual_keywords $ &lexed) is Ok tokens =
      inside = tokens.iter!.any (t -> t.kind is voltaic_lexer.TokenKind.MacroBody { .. } and t.span.0 <= at.0 and at.0 < t.span.1)
      | not inside = Vec.new!
      | _          = vec $ "this is inside a macro body, which Voltaic copies through as Rust: write Rust there, `f(x)` and not `f x`, or pass Voltaic expressions as `\\->` arguments, as in `vec! \\-> f x \\-> g y`".to_string!
    | _                                                                                                      = Vec.new!

macro_hint : &RustcMessage -> &str -> Span -> Option String
macro_hint message vlt_source at =
  | message.code.as_deref! != Some "E0423" = None
  | _                                      =
    marker = "found macro `"
    opened = message.message.find marker + marker.len!
    rest   = &message.message[opened..message.message.len!]
    name   = &rest[0..rest.find '`']
    | name != "print" = Some $ format "`{name}` is a macro: mark it with `!` and open each argument with `\\->`, as in `{name}! \\-> x`"
    | _               =
      line    = vlt_source[at.0..vlt_source.len!].lines!.next!.unwrap_or ""
      written = ((line.strip_prefix "print").unwrap_or "").trim!
      plain   = not written.is_empty! and written.chars!.all (c -> c.is_alphanumeric! or c == '_' or c == '.')
      shown =
        | plain = written
        | _     = "…"
      Some $ format "`print` takes a string literal and prints it as a line: write `print \"{{{shown}}}\"`"
```

`remap_file` is the same mapping with only the map and the source in hand, for a
caller that does not hold the generated text. It returns `None` for an unmapped line.

```voltaic
pub remap_file : &RustcMessage -> &SourceMap -> &str -> &str -> Option Diagnostic
remap_file message map vlt_path vlt_source =
  origin  = map.origin message.line
  shifted = origin.map_col message.col
  offset  = .unwrap_or_else (-> (char_offset vlt_source origin.src_line 1).unwrap_or 0) $ .or_else (-> char_offset vlt_source origin.src_line origin.src_col) $ ~char_offset vlt_source origin.src_line shifted
  n       = vlt_source.len!
  width   = vlt_source[offset..n].chars!.next!.map_or 0 char.len_utf8
  Some (Diagnostic
    code: code_of message
    severity: severity_of message
    message: message.message.clone!
    span: (offset, offset + width)
    related: Vec.new!
    notes: Vec.new!
    help: None
    path: vlt_path.to_string!
    source: vlt_source.to_string!)

@cfg test
parsed_map : SourceMap
parsed_map = .expect "the fixture map parses" $ voltaic_diag.parse_map "voltaic-map 1 p.vlt\n1 1 1 1\n2 2 3 5\n3 -\n"

test "a parsed map narrows by line and column alone"
  d = .expect "line 2 is mapped" $ remap_file (&message_at 2 7) (&parsed_map!) "p.vlt" VLT
  assert_eq d.path "p.vlt"
  assert_eq (&VLT[d.span.0..d.span.1]) "+"
  assert_eq d.code.text! "E0277"

test "a parsed map clamps a column past the line"
  d = .expect "line 2 is mapped" $ remap_file (&message_at 2 99) (&parsed_map!) "p.vlt" VLT
  assert_eq (voltaic_diag.line_col VLT d.span.0) (2, 3)

test "a parsed map declines a synthetic line"
  assert $ (remap_file (&message_at 3 1) (&parsed_map!) "p.vlt" VLT).is_none!

@cfg test
VLT : &str = "add = (a: i32, b: i32): i32 ->\n  a + \"x\"\n"

@cfg test
VRS : &str = "fn add(a: i32, b: i32) -> i32 {{\n    a + \"x\"\n}}\n"

@cfg test
map_of : SourceMap
map_of = SourceMap.new "p.vlt" (vec (Some (voltaic_diag.Origin span: (0, 30) src_line: 1 src_col: 1 gen_col: 1)) (Some (voltaic_diag.Origin span: (33, 40) src_line: 2 src_col: 3 gen_col: 5)) None)

@cfg test
message_at line col = RustcMessage
  path: "p.vrs".to_string!
  line: line
  col: col
  level: "error".to_string!
  code: Some $ "E0277".to_string!
  message: "cannot add `&str` to `i32`".to_string!

@cfg test
run : &RustcMessage -> voltaic_diag.Diagnostic
run m = remap m (&map_of!) "p.vlt" VLT "p.vrs" VRS

test "narrows to the exact character on a verbatim line"
  d = run $ &message_at 2 7
  assert_eq d.path "p.vlt"
  assert_eq (&VLT[d.span.0..d.span.1]) "+"
  assert_eq d.code.text! "E0277"
  assert_eq d.message "cannot add `&str` to `i32`" "rustc's message passes through"
  assert $ d.help.is_none!

test "underlines the whole span when the column misses"
  d = run $ &message_at 2 99
  assert_eq d.span (33, 40)
  assert_eq (&VLT[d.span.0..d.span.1]) "a + \"x\""

test "reports a synthetic line against the generated file"
  d = run $ &message_at 3 1
  assert_eq d.path "p.vrs"
  assert_eq d.source VRS
  help = d.help.expect "a synthetic line should explain itself"
  assert (help.contains "Voltaic generated") "{help}"
  assert (help.contains "p.vrs:3:1") "{help}"

test "reports an unmapped line against the generated file"
  d = run $ &message_at 99 1
  assert_eq d.path "p.vrs"

test "falls back to the level when rustc gave no code"
  mut m = message_at 2 7
  m.code = None
  m.level = "warning".to_string!
  assert_eq (run $ &m).code.text! "warning"
```

The geometry. `char_offset` converts a line and column of the source to a byte offset,
and `generated_offset` does it for the generated text. `tokens` splits a line into
rough tokens. `refine_col` finds which token of the generated line the message's
column is in and looks for the same token on the source line, and `narrow` shrinks a
span to that token.

```voltaic
pub(crate) char_offset : &str -> usize -> usize -> Option usize
char_offset source line col = 'done
  | line == 0 or col == 0 = None
  | _                     =
    offset = 0
    it = source.lines!.enumerate!
    loop
      Some pair = it.next! else break
      n    = pair.0
      text = pair.1
      | n + 1 == line =
        | text.chars!.count! < col - 1 =
          break 'done None
        within : usize = ((text.chars!.take (col - 1)).map char.len_utf8).sum!
        break 'done Some $ offset + within
      offset += text.len! + 1
    None

@cfg test
SRC_CHAR_OFFSET : &str = "ab\n  cd\n"

test "resolves a position"
  assert_eq (char_offset SRC_CHAR_OFFSET 1 1) (Some 0)
  assert_eq (char_offset SRC_CHAR_OFFSET 2 3) (Some 5)
  assert_eq (&SRC_CHAR_OFFSET[5..7]) "cd"

test "allows the position just past a line"
  assert_eq (char_offset SRC_CHAR_OFFSET 1 3) (Some 2)

test "declines a column past the line"
  assert_eq (char_offset SRC_CHAR_OFFSET 1 9) None

test "declines a line past the text"
  assert_eq (char_offset SRC_CHAR_OFFSET 9 1) None

test "declines a zero line or column"
  assert_eq (char_offset SRC_CHAR_OFFSET 0 1) None
  assert_eq (char_offset SRC_CHAR_OFFSET 1 0) None

test "counts characters and returns bytes"
  assert_eq (char_offset "é x\n" 1 2) (Some 2)
  assert_eq (&"é x\n"[2..3]) " "

pub(crate) generated_offset : &str -> usize -> usize -> usize
generated_offset source line col = .unwrap_or_else (-> source.len!.saturating_sub 1) $ char_offset source line col

@cfg test
SRC_GENERATED_OFFSET : &str = "fn main() {{\n}}\n"

test "resolves a real position"
  assert_eq (generated_offset SRC_GENERATED_OFFSET 2 1) 12
  assert_eq (SRC_GENERATED_OFFSET[12..13].chars!.next!) (Some '}')

test "clamps a position past the end"
  assert_eq (generated_offset SRC_GENERATED_OFFSET 99 99) (SRC_GENERATED_OFFSET.len! - 1)

test "survives an empty source"
  assert_eq (generated_offset "" 1 1) 0

pub(crate) tokens : &str -> Vec (usize, String)
tokens text =
  chars : Vec char = text.chars!.collect!
  found : Vec (usize, String) = Vec.new!
  at = 0
  loop
    | at >= chars.len! =
      break
    ch    = chars[at]
    start = at
    | ch.is_whitespace!                =
      at += 1
      ()
    | ch.is_alphanumeric! or ch == '_' =
      loop
        | at >= chars.len! or not (chars[at].is_alphanumeric! or chars[at] == '_') =
          break
        at += 1
      word : String = chars[start..at].iter!.collect!
      found.push (start + 1, word)
      ()
    | ch == '"'                        =
      at += 1
      loop
        | at >= chars.len! =
          break
        c = chars[at]
        at += 1
        | c == '\\' =
          at += 1
          ()
        | c == '"'  =
          break
      end             = at.min chars.len!
      quoted : String = chars[start..end].iter!.collect!
      found.push (start + 1, quoted)
      ()
    | _                                =
      at += 1
      found.push (start + 1, ch.to_string!)
  found

pub(crate) refine_col : &str -> usize -> usize -> &str -> usize -> usize -> usize
refine_col vrs_source vrs_line vrs_col vlt_source vlt_line shifted =
  | vrs_source.lines!.nth (vrs_line.saturating_sub 1) is Some gen_text =
    | vlt_source.lines!.nth (vlt_line.saturating_sub 1) is Some src_text =
      gen_tokens = tokens gen_text
      src_tokens = tokens src_text
      | gen_tokens.iter!.position (t -> t.0 == vrs_col) is Some idx =
        word = &gen_tokens[idx].1
        | src_tokens.iter!.any (t -> t.0 == shifted and &t.1 == word) = shifted
        | _                                                           =
          nth = ((gen_tokens.iter!.take idx).filter (t -> &t.1 == word)).count!
          | (src_tokens.iter!.filter (t -> &t.1 == word)).nth nth is Some hit = hit.0
          | _                                                                 = shifted
      | _                                                           = shifted
    | _                                                                  = shifted
  | _                                                                  = shifted

test "a token keeps its place across a restructured line"
  gen = "    let x = a + \"y\";"
  src = "  x = a + \"y\""
  assert_eq (refine_col gen 1 15 src 1 19) 9
  assert_eq (refine_col gen 1 13 src 1 11) 7

test "a column already on the token is kept"
  assert_eq (refine_col "a + b" 1 3 "a + b" 1 3) 3

test "a token the source lacks keeps the shift"
  assert_eq (refine_col "let q" 1 1 "q" 1 1) 1

pub(crate) narrow : Span -> &str -> usize -> usize -> Span
narrow span source line col =
  | char_offset source line col is Some offset =
    | offset < span.0 or offset >= span.1 = span
    | _                                   =
      n     = source.len!
      width = source[offset..n].chars!.next!.map_or 1 char.len_utf8
      (offset, offset + width)
  | _                                          = span

@cfg test
SRC_NARROW : &str = "add = (a: i32, b: i32): i32 ->\n  a + \"x\"\n"

@cfg test
SPAN : (usize, usize) = (33, 40)

test "narrows to one character inside the span"
  got = narrow SPAN SRC_NARROW 2 5
  assert_eq (&SRC_NARROW[got.0..got.1]) "+"

test "keeps the span when the column is past the line"
  assert_eq (narrow SPAN SRC_NARROW 2 99) SPAN

test "keeps the span when the position is elsewhere"
  assert_eq (narrow SPAN SRC_NARROW 1 1) SPAN

test "keeps the span when the line does not exist"
  assert_eq (narrow SPAN SRC_NARROW 99 1) SPAN

test "narrows to a whole multibyte character"
  src  = "x : ()\nx =\n  é\n"
  span = (13, 15)
  assert_eq (&src[span.0..span.1]) "é" "the premise of this test"
  got = narrow span src 3 3
  assert_eq (&src[got.0..got.1]) "é"
```

A `RustcMessage` is one message in rustc's short format: path, line, column, level,
optional code and text. `parse` reads one line of it.

```voltaic
@derive Debug Clone PartialEq Eq
pub data RustcMessage
  pub path    String
  pub line    usize
  pub col     usize
  pub level   String
  pub code    (Option String)
  pub message String

  pub is_error : bool
  is_error = level == "error"

pub RustcMessage.parse : &str -> Option Self
RustcMessage.parse line =
  head     = line.split_once ": "
  position = head.0
  rest     = head.1

  tail = (position.rsplit_once ':')?
  col : usize     = tail.1.parse!.ok!
  stem            = (tail.0.rsplit_once ':')?
  line_no : usize = stem.1.parse!.ok!

  labelled = rest.split_once ": "
  label     = labelled.0
  message   = labelled.1
  bracketed = ~label.split_once '['
  level     = bracketed.as_ref!.map_or label (parts -> parts.0)
  code      = bracketed.as_ref!.map (parts -> (parts.1.trim_end_matches ']').to_string!)
  | level != "error" and level != "warning" = None
  | _                                       = Some (RustcMessage
    path: stem.0.to_string!
    line: line_no
    col: col
    level: level.to_string!
    code: code
    message: message.to_string!)

test "parses a coded error"
  m = .expect "should parse" $ RustcMessage.parse ".tmp/typeerr.vrs:6:24: error[E0308]: mismatched types: expected `i32`, found `&str`"
  assert_eq m.path ".tmp/typeerr.vrs"
  assert_eq (m.line, m.col) (6, 24)
  assert_eq m.level "error"
  assert_eq m.code.as_deref! (Some "E0308")
  assert_eq m.message "mismatched types: expected `i32`, found `&str`" "the message keeps rustc's own colons"
  assert $ m.is_error!

test "keeps a message containing a colon"
  m = .expect "should parse" $ RustcMessage.parse ".tmp/tail.vrs:2:7: error[E0277]: cannot add `&str` to `i32`: no implementation for `i32 + &str`"
  assert_eq m.message "cannot add `&str` to `i32`: no implementation for `i32 + &str`"

test "parses an uncoded warning"
  m = .expect "should parse" $ RustcMessage.parse "main.vrs:3:9: warning: unused variable: `x`"
  assert_eq m.level "warning"
  assert_eq m.code None
  assert_eq m.message "unused variable: `x`"
  assert $ not m.is_error!

test "declines the summary line"
  assert_eq (RustcMessage.parse "error: aborting due to 1 previous error") None

test "declines an unpositioned note"
  assert_eq (RustcMessage.parse "note: run with `RUST_BACKTRACE=1`") None
  assert_eq (RustcMessage.parse "") None

test "survives a colon in the path"
  m = .expect "should parse" $ RustcMessage.parse "C:\\out\\main.vrs:6:24: error[E0308]: mismatched types"
  assert_eq m.path "C:\\out\\main.vrs"
  assert_eq (m.line, m.col) (6, 24)

test "declines an unknown level"
  assert_eq (RustcMessage.parse "main.vrs:1:1: help: try this") None
```
