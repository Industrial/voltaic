# Scanning tokens

The scanners here each read one construct at the cursor and return its token kind or a
`LexError`. [`lex`](lex.vlt.md) chooses which to call from the next character.

`ASSIGNABLE_OPERATORS` is the closed set of spellings a program may declare as its own
operator, `<+>` and its kin; each is lexed as one `UserOp` token.
`is_ident_start` and `is_ident_continue` are ASCII identifier characters, and
`is_superscript` the characters of a superscript exponent such as `x²`.

```voltaic
@!voltaic::propagate

import crate::layout::dedent_block
import crate::scan_rust::{skip_rust_block_comment, skip_rust_quote, skip_rust_string, skip_rust_word}
import crate::{LexError, TokenKind}

pub const ASSIGNABLE_OPERATORS : &[&str] = &["<+>", "<->", "<*>", "</>", "<%>", "<|>", "<&>", "<^>", "<=>", "<~>", "<$>", "<?>"]

pub(crate) is_ident_continue : char -> bool
is_ident_continue c = c.is_ascii_alphanumeric () || c == '_'

pub(crate) is_ident_start : char -> bool
is_ident_start c = c.is_ascii_alphabetic () || c == '_'

pub(crate) is_superscript : char -> bool
is_superscript c = "⁰¹²³⁴⁵⁶⁷⁸⁹⁻".contains c
```

`OPERATOR_TABLE` is every fixed operator with its token kind, longest spelling first, so
`scan_operator` can take the first entry the input starts with and get the longest match.

```voltaic
pub(crate) const OPERATOR_TABLE : &[(&str, TokenKind)] = &[("...", TokenKind::DotDotDot), ("..=", TokenKind::DotDotEq), ("??=", TokenKind::CoalesceEq), (">>>", TokenKind::Compose), ("<<<", TokenKind::ComposeBack), ("<<=", TokenKind::ShlEq), (">>=", TokenKind::ShrEq), ("..", TokenKind::DotDot), (".(", TokenKind::DotParen), (".+", TokenKind::DotPlus), (".-", TokenKind::DotMinus), (".*", TokenKind::DotStar), ("./", TokenKind::DotSlash), (".%", TokenKind::DotPercent), ("??", TokenKind::Coalesce), ("&:", TokenKind::AmpColon), ("@@", TokenKind::AtAt), ("::", TokenKind::ColonColon), (":=", TokenKind::ColonEq), ("->", TokenKind::Arrow), ("<-", TokenKind::DrawArrow), ("=>", TokenKind::FatArrow), ("==", TokenKind::EqEq), ("!=", TokenKind::Ne), ("<=", TokenKind::Le), (">=", TokenKind::Ge), ("&&", TokenKind::AndAnd), ("||", TokenKind::OrOr), ("+=", TokenKind::PlusEq), ("-=", TokenKind::MinusEq), ("*=", TokenKind::StarEq), ("/=", TokenKind::SlashEq), ("%=", TokenKind::PercentEq), ("^=", TokenKind::CaretEq), ("&=", TokenKind::AmpEq), ("|=", TokenKind::OrEq), ("<<", TokenKind::Shl), (">>", TokenKind::Shr), ("(", TokenKind::LParen), (")", TokenKind::RParen), ("[", TokenKind::LBracket), ("]", TokenKind::RBracket), ("{{", TokenKind::LBrace), ("}}", TokenKind::RBrace), ("@", TokenKind::At), ("?", TokenKind::Question), (":", TokenKind::Colon), ("\\", TokenKind::Backslash), ("$", TokenKind::Dollar), (",", TokenKind::Comma), (".", TokenKind::Dot), (";", TokenKind::Semi), ("=", TokenKind::Eq), ("+", TokenKind::Plus), ("-", TokenKind::Minus), ("*", TokenKind::Star), ("/", TokenKind::Slash), ("%", TokenKind::Percent), ("<", TokenKind::Lt), (">", TokenKind::Gt), ("!", TokenKind::Bang), ("&", TokenKind::Amp), ("|", TokenKind::Or), ("^", TokenKind::Caret), ("~", TokenKind::Tilde)]
```

`scan_byte` reads a byte literal, a byte string or a raw byte string after `b`.

```voltaic
pub(crate) scan_byte : &mut Cursor -> Result TokenKind LexError
scan_byte cur =
  start = cur.pos ()

  cur.bump ()

  | cur.eat "'" =
    ch =
      | cur.peek () == Some '\\' =
        cur.bump ()
        scan_escape cur
      | _                        =
        | cur.bump () is Some c = c
        | cur.bump () is None   =
          return Err (LexError {
            code = Code::UnterminatedByteLiteral,
            help = None,
            message = "unterminated byte literal".to_string (),
            span = (start, cur.pos ()),
          })
    | !cur.eat "'" =
      return Err (LexError {
        code = Code::UnterminatedByteLiteral,
        help = None,
        message = "unterminated byte literal".to_string (),
        span = (start, cur.pos ()),
      })
    value =
      | (u8::try_from $ u32::from ch) is Ok v  = v
      | (u8::try_from $ u32::from ch) is Err _ =
        return Err (LexError {
          code = Code::UnterminatedByteLiteral,
          help = None,
          message = format! \-> "`{ch}` is not a single byte",
          span = (start, cur.pos ()),
        })
    return Ok $ TokenKind::Byte value

  | cur.eat "\"" =
    mut text = String::new ()
    loop
      | !!cur.starts_with "\"" =
        break

      | cur.is_eof () =
        return Err (LexError {
          code = Code::UnterminatedByteLiteral,
          help = None,
          message = "unterminated byte string".to_string (),
          span = (start, cur.pos ()),
        })

      | cur.peek () == Some '\\' =
        cur.bump ()
        text.push (scan_escape cur)
      | _                        = text.push (cur.bump ().expect "not at eof")
    cur.eat "\""
    return Ok $ TokenKind::ByteStr text

  Err (LexError {
    code = Code::UnterminatedByteLiteral,
    help = None,
    message = "`b` must be followed by `'` or `\"`".to_string (),
    span = (start, cur.pos ()),
  })
```

`scan_comment` classifies text starting at `--`: `-- |` is a doc comment, `-- !` an inner
doc comment, and `--` followed by a space, another dash or the end of the line a line
comment. It answers how many characters the marker takes. `--` followed by anything else is
an operator, not a comment.

```voltaic
pub(crate) scan_comment : &str -> Option (TriviaKind, usize)
scan_comment rest =
  after = rest.strip_prefix "--"

  | (after.strip_prefix " |").is_some () =
    return Some (TriviaKind::DocComment, 4)

  | (after.strip_prefix " !").is_some () =
    return Some (TriviaKind::InnerDocComment, 4)

  opens =
    | after.chars ().next () is None   = true
    | after.chars ().next () is Some c = c.is_whitespace () || c == '-'
  opens.then_some (TriviaKind::LineComment, 2)

test "a dash dash space opens a line comment"
  assert_eq! \-> scan_comment "-- hello" \-> Some (TriviaKind::LineComment, 2)

test "a bare dash dash at end of line opens one"
  assert_eq! \-> scan_comment "--" \-> Some (TriviaKind::LineComment, 2)
  assert_eq! \-> scan_comment "--\n" \-> Some (TriviaKind::LineComment, 2)

test "a run of dashes opens one"
  assert_eq! \-> scan_comment "-----" \-> Some (TriviaKind::LineComment, 2)

test "the doc markers are recognised"
  assert_eq! \-> scan_comment "-- | outer" \-> Some (TriviaKind::DocComment, 4)
  assert_eq! \-> scan_comment "-- ! inner" \-> Some (TriviaKind::InnerDocComment, 4)

test "dashes against a digit are not a comment"
  assert_eq! \-> scan_comment "--1" \-> None

test "dashes against an identifier are not a comment"
  assert_eq! \-> scan_comment "--x" \-> None

test "a single dash is not a comment"
  assert_eq! \-> scan_comment "-" \-> None
  assert_eq! \-> scan_comment "- 1" \-> None
  assert_eq! \-> scan_comment "-> x" \-> None

test "text that is not dashes is not a comment"
  assert_eq! \-> scan_comment "hello" \-> None
  assert_eq! \-> scan_comment "" \-> None
```

`scan_cstring` reads a C string literal after `c`.

```voltaic
pub(crate) scan_cstring : &mut Cursor -> Result TokenKind LexError
scan_cstring cur =
  start = cur.pos ()
  cur.bump ()
  cur.eat "\""

  mut text = String::new ()
  loop
    | !!cur.starts_with "\"" =
      break

    | cur.is_eof () =
      return Err (LexError {
        code = Code::UnterminatedByteLiteral,
        help = None,
        message = "unterminated C string".to_string (),
        span = (start, cur.pos ()),
      })

    | cur.peek () == Some '\\' =
      cur.bump ()
      text.push (scan_escape cur)
    | _                        = text.push (cur.bump ().expect "not at eof")
  cur.eat "\""
  Ok $ TokenKind::CStr text
```

`scan_escape` decodes one backslash escape: `\n`, `\r`, `\t`, `\0`, `\\`, the quotes and
`\#`, `\x` with exactly two hex digits, and `\u{…}` naming a Unicode scalar value. An unknown escape is `VLT0009`. `decode` is the test-only wrapper
over it.

```voltaic
pub(crate) scan_escape : &mut Cursor -> Result char LexError
scan_escape cur =
  start = cur.pos ().saturating_sub 1

  ch =
    | cur.bump () is Some c = c
    | cur.bump () is None   =
      return Err (LexError {
        code = Code::UnknownEscape,
        help = None,
        message = "unterminated escape sequence".to_string (),
        span = (start, cur.pos ()),
      })

  decoded : Result char String =
    | ch is 'n'   = Ok '\n'
    | ch is 'r'   = Ok '\r'
    | ch is 't'   = Ok '\t'
    | ch is '0'   = Ok '\0'
    | ch is '\\'  = Ok '\\'
    | ch is '"'   = Ok '"'
    | ch is '\''  = Ok '\''
    | ch is '#'   = Ok '#'
    | ch is 'x'   =
      at = cur.pos ()
      cur.bump ()
      cur.bump ()
      text = cur.slice (at, cur.pos ())
      | text.len () != 2 || !text.chars ().all (\c -> c.is_ascii_hexdigit ()) = Err $ "`\\x` takes exactly two hexadecimal digits".to_string ()
      | _                                                                     =
        | u8::from_str_radix text 16 is Ok v  = Ok $ char::from v
        | u8::from_str_radix text 16 is Err _ = Err $ format! \-> "`\\x{text}` is not a valid byte escape"
    | ch is 'u'   =
      | !cur.eat "{{" = Err $ "`\\u` must be followed by `{{`".to_string ()
      | _             =
        digits = cur.eat_while (\c -> c.is_ascii_hexdigit ())
        text   = (cur.slice digits).to_string ()
        | !cur.eat "}}" = Err $ "unterminated `\\u{{…}}` escape".to_string ()
        | _             =
          | u32::from_str_radix (&text) 16 is Err _    = Err $ format! \-> "`\\u{{{text}}}` is not valid hexadecimal"
          | u32::from_str_radix (&text) 16 is Ok value =
            | char::from_u32 value is Some c = Ok c
            | char::from_u32 value is None   = Err $ format! \-> "`\\u{{{text}}}` is not a Unicode scalar value"
    | ch is other = Err $ format! \-> "unknown escape sequence `\\{other}`"

  | decoded is Ok c        = Ok c
  | decoded is Err message = Err (LexError {
    code = Code::UnknownEscape,
    help = None,
    message,
    span = (start, cur.pos ()),
  })

@cfg test
decode : &str -> Result char String
decode after_backslash =
  mut cur = Cursor::new after_backslash
  .map_err (\e -> e.message) $ ~scan_escape $ &mut cur

test "decodes the simple escapes"
  assert_eq! \-> decode "n" \-> Ok '\n'
  assert_eq! \-> decode "t" \-> Ok '\t'
  assert_eq! \-> decode "0" \-> Ok '\0'
  assert_eq! \-> decode "\\" \-> Ok '\\'
  assert_eq! \-> decode "\"" \-> Ok '"'
  assert_eq! \-> decode "#" \-> Ok '#'

test "decodes byte and unicode escapes"
  assert_eq! \-> decode "x41" \-> Ok 'A'
  assert_eq! \-> decode "u{{1F600}}" \-> Ok '\u{1F600}'

test "rejects a malformed escape"
  assert! \-> (decode "q").is_err () \-> "unknown escape should fail"
  assert! \-> (decode "x4").is_err () \-> "short byte escape should fail"
  assert! \-> (decode "u41").is_err () \-> "missing brace should fail"
  assert! \-> (decode "u{{D800}}").is_err () \-> "a surrogate is not a scalar value"
```

`scan_number` reads an integer or a float: decimal, `0x`, `0o` and `0b` prefixes,
underscores between digits, a fraction, an exponent and a type suffix. A malformed number
is `VLT0010`. `scan_number_probe` is its test-only wrapper.

```voltaic
pub(crate) scan_number : &mut Cursor -> Result TokenKind LexError
scan_number cur =
  start = cur.pos ()

  | cur.peek () == Some '0' =
    radix = (cur.peek_at 1).unwrap_or '\0'
    pair : (&str, fn(char) -> bool) =
      | radix is 'x' or 'X' = ("hexadecimal", \c -> c.is_ascii_hexdigit ())
      | radix is 'o' or 'O' = ("octal", \c -> ('0'..='7').contains (&c))
      | radix is 'b' or 'B' = ("binary", \c -> c == '0' || c == '1')
      | _                   = ("", \_c -> false)
    name  = pair.0
    valid = pair.1
    | !name.is_empty () =
      cur.bump ()
      cur.bump ()
      digits = cur.eat_while (\c -> valid c || c == '_')
      | (cur.slice digits).chars ().all (== '_') =
        return Err (LexError {
          code = Code::MalformedNumber,
          help = None,
          message = format! \-> "{name} literal has no digits",
          span = (start, cur.pos ()),
        })
      cur.eat_while (\c -> c.is_ascii_alphanumeric () || c == '_')
      return Ok $ TokenKind::Int $ (cur.slice (start, cur.pos ())).to_string ()

  cur.eat_while (\c -> c.is_ascii_digit () || c == '_')

  mut is_float = false
  before         = cur.slice (0, start)
  is_tuple_index = before.ends_with '.' && !before.ends_with ".."

  | !is_tuple_index && cur.peek () == Some '.' && (cur.peek_at 1).is_some_and (\c -> c.is_ascii_digit ()) =
    is_float := true
    cur.bump ()
    cur.eat_while (\c -> c.is_ascii_digit () || c == '_')

  exponent =
    | cur.peek () is Some 'e' or Some 'E' = true
    | _                                   = false
  | exponent && (cur.peek_at 1).is_some_and (\c -> c.is_ascii_digit () || c == '+' || c == '-') =
    is_float := true
    cur.bump ()
    signed =
      | cur.peek () is Some '+' or Some '-' = true
      | _                                   = false
    | signed = cur.bump ()
    digits = cur.eat_while (\c -> c.is_ascii_digit () || c == '_')
    | (cur.slice digits).is_empty () =
      return Err (LexError {
        code = Code::MalformedNumber,
        help = None,
        message = "exponent has no digits".to_string (),
        span = (start, cur.pos ()),
      })

  cur.eat_while (\c -> c.is_ascii_alphanumeric () || c == '_')

  text = (cur.slice (start, cur.pos ())).to_string ()
  | is_float =
    return Ok $ TokenKind::Float text
  Ok $ TokenKind::Int text

@cfg test
scan_number_probe : &str -> (TokenKind, usize)
scan_number_probe src =
  mut cur = Cursor::new src
  kind    = .expect "should scan_number_probe" $ scan_number $ &mut cur
  (kind, cur.pos ())

test "scans decimal integers with separators"
  one = scan_number_probe "1_000_000"
  assert_eq! \-> one.0 \-> TokenKind::Int $ "1_000_000".into ()
  two = scan_number_probe "42"
  assert_eq! \-> two.0 \-> TokenKind::Int $ "42".into ()

test "scans radix prefixes"
  hex = scan_number_probe "0xDEAD_beef"
  assert_eq! \-> hex.0 \-> TokenKind::Int $ "0xDEAD_beef".into ()
  oct = scan_number_probe "0o755"
  assert_eq! \-> oct.0 \-> TokenKind::Int $ "0o755".into ()
  bin = scan_number_probe "0b1010"
  assert_eq! \-> bin.0 \-> TokenKind::Int $ "0b1010".into ()

test "scans floats with exponents"
  plain = scan_number_probe "2.5"
  assert_eq! \-> plain.0 \-> TokenKind::Float $ "2.5".into ()
  signed = scan_number_probe "2.5e-3"
  assert_eq! \-> signed.0 \-> TokenKind::Float $ "2.5e-3".into ()
  upper = scan_number_probe "1E10"
  assert_eq! \-> upper.0 \-> TokenKind::Float $ "1E10".into ()

test "carries a type suffix verbatim"
  int = scan_number_probe "42u8"
  assert_eq! \-> int.0 \-> TokenKind::Int $ "42u8".into ()
  float = scan_number_probe "1.5f64"
  assert_eq! \-> float.0 \-> TokenKind::Float $ "1.5f64".into ()

test "leaves a range operator alone"
  ranged = scan_number_probe "1..10"
  assert_eq! \-> ranged.0 \-> TokenKind::Int $ "1".into ()
  assert_eq! \-> ranged.1 \-> 1 \-> "the cursor stops before `..`"

test "leaves a method call alone"
  called = scan_number_probe "1.abs()"
  assert_eq! \-> called.0 \-> TokenKind::Int $ "1".into ()
  assert_eq! \-> called.1 \-> 1

test "reads a tuple index after a dot as an integer"
  mut cur = Cursor::new "t.0.1"
  cur.reset_to 2
  index = (scan_number $ &mut cur).expect "should scan the index"
  assert_eq! \-> index \-> TokenKind::Int $ "0".into ()
  assert_eq! \-> cur.pos () \-> 3

test "still reads a float after a range"
  mut cur = Cursor::new "0..0.5"
  cur.reset_to 3
  bound = (scan_number $ &mut cur).expect "should scan the bound"
  assert_eq! \-> bound \-> TokenKind::Float $ "0.5".into ()

test "rejects a radix prefix with no digits"
  mut cur = Cursor::new "0x"
  assert! \-> (scan_number $ &mut cur).is_err ()
```

`scan_operator` tries the declarable spellings first, then `OPERATOR_TABLE`, and answers
`None` when neither matches.

```voltaic
pub(crate) scan_operator : &mut Cursor -> Option TokenKind
scan_operator cur =
  mut it = ASSIGNABLE_OPERATORS.into_iter ()
  loop
    Some spelling = it.next () else break
    | cur.eat spelling =
      return Some $ TokenKind::UserOp $ spelling.to_string ()
  mut it = OPERATOR_TABLE.into_iter ()
  loop
    Some entry = it.next () else break
    | cur.eat entry.0 =
      return Some $ entry.1.clone ()
  None

@cfg test
scan_operator_probe : &str -> (Option TokenKind, usize)
scan_operator_probe src =
  mut cur = Cursor::new src
  kind    = scan_operator $ &mut cur
  (kind, cur.pos ())

test "longer operators are tried before their prefixes"
  mut it = OPERATOR_TABLE.iter ().enumerate ()
  loop
    Some outer = it.next () else break
    i    = outer.0
    left = outer.1
    text = left.0
    mut it1 = OPERATOR_TABLE.iter ().enumerate ()
    loop
      Some inner = it1.next () else break
      j     = inner.0
      right = inner.1
      other = right.0
      | i != j && text.starts_with other && text.len () > other.len () = assert! \-> i < j \-> "`{text}` must be listed before its prefix `{other}`"

test "scans the three character operators whole"
  assert_eq! \-> scan_operator_probe "..." \-> (Some TokenKind::DotDotDot, 3)
  assert_eq! \-> scan_operator_probe "..=" \-> (Some TokenKind::DotDotEq, 3)
  assert_eq! \-> scan_operator_probe "??=" \-> (Some TokenKind::CoalesceEq, 3)
  assert_eq! \-> scan_operator_probe ">>>" \-> (Some TokenKind::Compose, 3)
  assert_eq! \-> scan_operator_probe "<<<" \-> (Some TokenKind::ComposeBack, 3)
  assert_eq! \-> scan_operator_probe "<<= 1" \-> (Some TokenKind::ShlEq, 3)
  assert_eq! \-> scan_operator_probe ">>= 1" \-> (Some TokenKind::ShrEq, 3)

test "scans the compound bitwise assignments whole"
  assert_eq! \-> scan_operator_probe "^= 1" \-> (Some TokenKind::CaretEq, 2)
  assert_eq! \-> scan_operator_probe "&= 1" \-> (Some TokenKind::AmpEq, 2)
  assert_eq! \-> scan_operator_probe "|= 1" \-> (Some TokenKind::OrEq, 2)
  assert_eq! \-> scan_operator_probe "| x" \-> (Some TokenKind::Or, 1)
  assert_eq! \-> scan_operator_probe "&x" \-> (Some TokenKind::Amp, 1)

test "the shifts keep their own spellings"
  assert_eq! \-> scan_operator_probe ">> 1" \-> (Some TokenKind::Shr, 2)
  assert_eq! \-> scan_operator_probe "<< 1" \-> (Some TokenKind::Shl, 2)
  assert_eq! \-> scan_operator_probe ">" \-> (Some TokenKind::Gt, 1)
  assert_eq! \-> scan_operator_probe "<" \-> (Some TokenKind::Lt, 1)

test "scans both range operators"
  assert_eq! \-> scan_operator_probe ".." \-> (Some TokenKind::DotDot, 2)
  assert_eq! \-> scan_operator_probe "..=10" \-> (Some TokenKind::DotDotEq, 3)

test "distinguishes the dot family"
  assert_eq! \-> scan_operator_probe ".+" \-> (Some TokenKind::DotPlus, 2)
  assert_eq! \-> scan_operator_probe ".(" \-> (Some TokenKind::DotParen, 2)
  assert_eq! \-> scan_operator_probe ".x" \-> (Some TokenKind::Dot, 1)

test "distinguishes the question family"
  assert_eq! \-> scan_operator_probe "??" \-> (Some TokenKind::Coalesce, 2)
  assert_eq! \-> scan_operator_probe "?." \-> (Some TokenKind::Question, 1)
  assert_eq! \-> scan_operator_probe "?" \-> (Some TokenKind::Question, 1)

test "distinguishes the at sigils"
  assert_eq! \-> scan_operator_probe "@@" \-> (Some TokenKind::AtAt, 2)
  assert_eq! \-> scan_operator_probe "@x" \-> (Some TokenKind::At, 1)

test "returns none for a non operator"
  assert_eq! \-> scan_operator_probe "abc" \-> (None, 0)

test "assignable operators precede their builtin prefixes"
  mut it = ASSIGNABLE_OPERATORS.into_iter ()
  loop
    Some spelling = it.next () else break
    mut it1 = OPERATOR_TABLE.into_iter ()
    loop
      Some entry = it1.next () else break
      builtin = entry.0
      | spelling.starts_with builtin && spelling.len () > builtin.len () =
        scanned = scan_operator_probe spelling
        assert_eq! \-> scanned \-> (Some $ TokenKind::UserOp $ spelling.to_string (), spelling.len ()) \-> "`{spelling}` must not be truncated to its builtin prefix `{builtin}`"

test "no builtin is shadowed by an assignable operator"
  assert_eq! \-> scan_operator_probe "<- x" \-> (Some TokenKind::DrawArrow, 2)
  assert_eq! \-> scan_operator_probe "<= 1" \-> (Some TokenKind::Le, 2)
  assert_eq! \-> scan_operator_probe "<< 1" \-> (Some TokenKind::Shl, 2)
  assert_eq! \-> scan_operator_probe "<<< f" \-> (Some TokenKind::ComposeBack, 3)
  assert_eq! \-> scan_operator_probe "< 1" \-> (Some TokenKind::Lt, 1)

test "scans every assignable operator whole"
  mut it = ASSIGNABLE_OPERATORS.into_iter ()
  loop
    Some spelling = it.next () else break
    assert_eq! \-> scan_operator_probe spelling \-> (Some $ TokenKind::UserOp $ spelling.to_string (), 3) \-> "`{spelling}` should scan_operator_probe as one token"
```

`scan_quote` reads what starts with `'`: a character literal or a lifetime label.

```voltaic
pub(crate) scan_quote : &mut Cursor -> Result TokenKind LexError
scan_quote cur =
  start = cur.pos ()
  mark  = cur.mark ()

  cur.bump ()

  decoded =
    | cur.peek () == Some '\\' =
      cur.bump ()
      (scan_escape cur).ok ()
    | _                        = cur.bump ()

  | decoded is Some ch && cur.peek () == Some '\'' =
    cur.bump ()
    return Ok $ TokenKind::Char ch
  | _                                              = ()

  cur.reset_to mark
  cur.bump ()
  name_span = cur.eat_while (\c -> c.is_ascii_alphanumeric () || c == '_')
  name      = (cur.slice name_span).to_string ()
  | name.is_empty () =
    return Err (LexError {
      code = Code::BadQuote,
      help = None,
      message = "a `'` must open a character literal or name a lifetime or label".to_string (),
      span = (start, cur.pos ()),
    })
  Ok $ TokenKind::Label name
```

`scan_raw_ident` reads a raw identifier, `r#name`, and `scan_raw_string` a raw string,
`r"…"` or `r#"…"#` with any number of hashes.

```voltaic
pub(crate) scan_raw_ident : &mut Cursor -> Result TokenKind LexError
scan_raw_ident cur =
  start = cur.pos ()
  cur.bump ()
  cur.bump ()
  cur.eat_while is_ident_continue
  Ok $ TokenKind::Ident $ (cur.slice (start, cur.pos ())).to_string ()

pub(crate) scan_raw_string : &mut Cursor -> Result TokenKind LexError
scan_raw_string cur =
  start = cur.pos ()
  cur.bump ()

  hash_span = cur.eat_while (== '#')
  hashes = (cur.slice hash_span).len ()

  | !cur.eat "\"" =
    return Err (LexError {
      code = Code::UnterminatedRawString,
      help = None,
      message = "a raw string must open with `\"` after `r` and any `#`".to_string (),
      span = (start, cur.pos ()),
    })

  pad = "#".repeat hashes
  closing    = format! \-> "\"{pad}"
  text_start = cur.pos ()
  loop
    | !!cur.starts_with (&closing) =
      break

    | cur.bump ().is_none () =
      return Err (LexError {
        code = Code::UnterminatedRawString,
        help = None,
        message = format! \-> "unterminated raw string; expected closing `{closing}`",
        span = (start, cur.pos ()),
      })
  text = (cur.slice (text_start, cur.pos ())).to_string ()
  cur.eat (&closing)
  Ok (TokenKind::RawStr {
    text,
    hashes,
  })
```

`scan_rust_block` takes the indented body after `rust` or a macro: every line indented
deeper than `base`, blank lines included, dedented. It answers `None`, without moving, when
the line does not end where the body would start.

```voltaic
pub(crate) scan_rust_block : &mut Cursor<'_> -> usize -> Option String
scan_rust_block cur base =
  mark = cur.mark ()
  cur.eat_spaces ()
  | cur.peek () != Some '\n' =
    cur.reset_to mark
    return None

  body_start = cur.pos () + 1
  mut end = None
  loop
    line_mark = cur.mark ()
    | cur.peek () != Some '\n' =
      break
    ~cur.bump ()
    width = cur.eat_spaces ()
    | cur.peek () == Some '\n' =
      continue

    | cur.is_eof () || width <= base =
      cur.reset_to line_mark
      break
    cur.eat_while (!= '\n')
    end := Some $ cur.pos ()

  stop = end?
  cur.reset_to stop
  Some $ dedent_block $ cur.slice (body_start, stop)
```

`scan_token_tree` moves past a bracketed macro argument, matching brackets and skipping
Rust strings, characters and comments inside it with the helpers in
[`scan_rust`](scan_rust.vlt.md).

```voltaic
pub(crate) scan_token_tree : &mut Cursor<'_> -> Result () LexError
scan_token_tree cur =
  start = cur.pos ()
  mut closers : Vec char = Vec::new ()
  loop
    at = cur.pos ()
    ch =
      | cur.bump () is Some c = c
      | cur.bump () is None   =
        return Err (LexError {
          code = Code::UnbalancedDelimiter,
          help = Some $ "close the macro body with its matching delimiter".to_string (),
          message = "unbalanced delimiter: this macro body is never closed".to_string (),
          span = (start, start + 1),
        })
    | ch is '('                            = closers.push ')'
    | ch is '['                            = closers.push ']'
    | ch is '{'                            = closers.push '}'
    | ch is ')' or ']' or '}'              =
      expected = closers.pop ()
      | expected != Some ch =
        wanted = expected.map_or ("nothing".to_string ()) (\c -> format! \-> "`{c}`")
        return Err (LexError {
          code = Code::UnbalancedDelimiter,
          help = Some $ format! \-> "expected {wanted} here",
          message = format! \-> "unbalanced delimiter: `{ch}` closes nothing open in this macro body",
          span = (at, at + 1),
        })

      | closers.is_empty () =
        return Ok ()
    | ch is '"'                            = skip_rust_string cur at
    | ch is '\''                           = skip_rust_quote cur
    | ch is '/' && cur.peek () == Some '/' =
      cur.eat_while (!= '\n')
      ()
    | ch is '/' && cur.peek () == Some '*' = skip_rust_block_comment cur at
    | ch is c && is_ident_start c          = skip_rust_word cur at
    | _                                    = ()
```
