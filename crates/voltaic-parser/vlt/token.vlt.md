# Token-level helpers

Helpers that work on tokens or token text rather than on the grammar.

`expr_from_tokens` parses the tokens of a string interpolation as one expression with a
`Parser` of its own, sharing the unit table and the label list with the enclosing file.

```voltaic
@!voltaic::propagate

import voltaic_lexer::{Span, Trivia, verbatim_triple}

import crate::ParseError
import crate::block::block_expr
import crate::expr::parse_expr
import crate::item::rewritten

pub(crate) expr_from_tokens : &[Token] -> Span -> &mut crate::unit::UnitTable -> &mut Vec crate::label::LabelUse -> Result Expr ParseError
expr_from_tokens tokens span units labels =
  mut toks = tokens.to_vec ()
  toks.push (Token {
    kind = TokenKind::Eof,
    span,
    ws_before = false,
    fresh_line = false,
    leading = Vec::new (),
    trailing = None,
  })
  mut p = Parser::new $ &toks
  p.units := units.clone ()
  expr = parse_expr (&mut p) 0
  *units := p.units.clone ()
  labels.append (&mut p.labels)
  | !p.at_eof () =
    return Err $ ParseError::r#with voltaic_diag::Code::ExpectedToken "an interpolation holds one expression; `}}` was expected here" (p.peek_span ())
  Ok expr
```

`inline_rust` reads a top-level `rust` block, `member_name` a member's name, and
`rust_hatch` an inline Rust escape. `reserved_word` and `reserved_given` build the error for
a keyword used as a name.

```voltaic
pub(crate) flush_word : &mut String -> &mut String -> &str -> &str -> ()
flush_word out word var subject =
  | word.is_empty () =
    return ()

  | word == var = out.push_str subject
  | _           = out.push_str word
  word.clear ()
  ()

pub(crate) inline_rust : &mut Parser -> Vec Trivia -> usize -> Result InlineRust ParseError
inline_rust p leading start =
  (p.expect (&TokenKind::Kw Keyword::Rust) "expected `rust`")?
  hatched = rust_hatch p
  Ok (InlineRust {
    code = hatched.0,
    span = (start, p.prev_span ().1),
    leading,
  })

pub(crate) is_word : char -> bool
is_word ch = ch.is_alphanumeric () || ch == '_'

pub(crate) member_name : &mut Parser -> &str -> Result Ident ParseError
member_name p message =
  | &p.peek ().kind is TokenKind::Kw kw =
    found = Ident {
      text = kw.text ().to_string (),
      span = p.peek_span (),
    }
    p.advance ()
    return Ok found
  ~p.ident message

pub(crate) reserved_word : &mut Parser -> ParseError
reserved_word p =
  debug_assert! \-> p.check (&TokenKind::Kw Keyword::Do) \-> "`reserved_word` reports a `do` that opens neither do-notation nor `do .method`"
  keyword = p.peek_span ()
  p.advance ()
  labelled =
    | p.peek ().kind is TokenKind::Label _ = true
    | _                                    = false
  | labelled = p.advance ()

  | p.check (&TokenKind::Newline) =
    _dropped = block_expr p None keyword.0
    ()
  ParseError::with_help Code::ReservedWord "`do` is reserved for do-notation and cannot stand here" "`do` begins do-notation — `do` with an indented block of rows under it (doc 103), or `do .method` (plan 86) — and nothing else, so it cannot be a name. A labelled block needs no `do`: `found = 'search` with the block under it" keyword

pub(crate) rust_hatch : &mut Parser -> Result (String, Span) ParseError
rust_hatch p =
  span = p.peek_span ()
  | &p.peek ().kind is TokenKind::RustBlock code =
    block_code = code.clone ()
    p.advance ()
    return Ok (block_code, span)
  TokenKind::Str {
    raw,
    ..
  } = &p.peek ().kind else return Err $ ParseError::expected "expected a `\"\"\"` block of Rust after `rust`, or an indented block on the lines under it" span
  literal = unbrace raw
  p.advance ()
  ~((verbatim_triple $ &literal).map (\code -> (code, span))).ok_or_else (\-> ParseError::expected "inline Rust needs a `\"\"\"` block or an indented one: a single-quoted string cannot hold Rust's own quotes" span)

pub(crate) rust_string_body : &str -> String
rust_string_body text =
  mut out = String::with_capacity $ text.len ()
  mut it = text.chars ()
  loop
    Some ch = it.next () else break
    | ch is '\\'                                          = out.push_str "\\\\"
    | ch is '"'                                           = out.push_str "\\\""
    | ch is '\n'                                          = out.push_str "\\n"
    | ch is '\r'                                          = out.push_str "\\r"
    | ch is '\t'                                          = out.push_str "\\t"
    | ch is '\0'                                          = out.push_str "\\0"
    | ch is c && (c.is_ascii_control () || c == '\u{7f}') =
      point = u32::from c
      out.push_str (&format! \-> "\\x{point | 02X}")
    | _                                                   = out.push ch
  out
```

`scan_run` finds `return` in the tail after a `<-` draw, where it would return from the
generated closure rather than the function
([doc 03 §7.6](<../../../docs/03 - Voltaic Surface Design.md>)).

```voltaic
pub(crate) scan_run : &[Stmt] -> bool -> &mut Vec ParseError -> ()
scan_run stmts in_tail problems =
  mut it = stmts.iter ().enumerate ()
  loop
    Some pair = it.next () else break
    i    = pair.0
    stmt = pair.1
    | &stmt.expr is Expr::Draw { .. } =
      from = i + 1
      n    = stmts.len ()
      scan_run (&stmts[from..n]) true problems
      return ()

    | in_tail && &stmt.expr is Expr::Return { .. } = problems.push (ParseError::r#with Code::ReturnInCallbackTail "`return` here returns from the closure `with` generates, not from the enclosing function — doc 03 §7.6. Use `?` to propagate, or restructure so the value is the callback's" stmt.span)
    mut it1 = stmt.expr.statement_blocks ().into_iter ()
    loop
      Some nested = it1.next () else break
      scan_run (&nested.stmts) in_tail problems
  ()
```

`substitute_var` rewrites a type variable in a signature's parameter and result types.
`token_text` spells a token back as source text, and `unbrace` drops a pair of enclosing
braces.

```voltaic
pub(crate) substitute_var : &mut Signature -> &str -> &str -> ()
substitute_var sig var subject =
  mut it = (&mut sig.params).into_iter ()
  loop
    Some param = it.next () else break
    | &mut param.ty is Some ty =
      ty.text := rewritten (&ty.text) var subject
  | &mut sig.ret is Some ret =
    ret.text := rewritten (&ret.text) var subject
  ()

pub(crate) token_text : &TokenKind -> String
token_text kind =
  | kind is TokenKind::Ident t                      = t.clone ()
  | kind is TokenKind::Kw kw                        = kw.text ().to_string ()
  | kind is TokenKind::Int t or TokenKind::Float t  = t.clone ()
  | kind is TokenKind::Char c                       = format! \-> "{c | ?}"
  | kind is TokenKind::Byte b                       =
    value = *b
    ch    = char::from value
    format! \-> "b{ch | ?}"
  | kind is TokenKind::Str { raw, .. }              = raw.clone ()
  | kind is TokenKind::Label name                   = format! \-> "'{name}"
  | kind is TokenKind::MacroBody { open, code, .. } =
    close =
      | open is '(' = ')'
      | open is '[' = ']'
      | _           = '}'
    format! \-> "{open}{code}{close}"
  | kind is TokenKind::ColonColon                   = "::".to_string ()
  | kind is TokenKind::Lt                           = "<".to_string ()
  | kind is TokenKind::Gt                           = ">".to_string ()
  | kind is TokenKind::Shr                          = ">>".to_string ()
  | kind is TokenKind::Compose                      = ">>>".to_string ()
  | kind is TokenKind::LParen                       = "(".to_string ()
  | kind is TokenKind::RParen                       = ")".to_string ()
  | kind is TokenKind::LBracket                     = "[".to_string ()
  | kind is TokenKind::RBracket                     = "]".to_string ()
  | kind is TokenKind::LBrace                       = "{{".to_string ()
  | kind is TokenKind::RBrace                       = "}}".to_string ()
  | kind is TokenKind::Comma                        = ",".to_string ()
  | kind is TokenKind::Semi                         = ";".to_string ()
  | kind is TokenKind::Amp                          = "&".to_string ()
  | kind is TokenKind::Star                         = "*".to_string ()
  | kind is TokenKind::Plus                         = "+".to_string ()
  | kind is TokenKind::Arrow                        = "->".to_string ()
  | kind is TokenKind::Colon                        = ":".to_string ()
  | kind is TokenKind::Eq                           = "=".to_string ()
  | kind is TokenKind::Bang                         = "!".to_string ()
  | kind is TokenKind::Dot                          = ".".to_string ()
  | kind is TokenKind::Question                     = "?".to_string ()
  | kind is TokenKind::FatArrow                     = "=>".to_string ()
  | kind is TokenKind::DrawArrow                    = "<-".to_string ()
  | kind is TokenKind::ComposeBack                  = "<<<".to_string ()
  | kind is TokenKind::Coalesce                     = "??".to_string ()
  | kind is TokenKind::CoalesceEq                   = "??=".to_string ()
  | kind is TokenKind::DotDotDot                    = "...".to_string ()
  | kind is TokenKind::DotDot                       = "..".to_string ()
  | kind is TokenKind::DotDotEq                     = "..=".to_string ()
  | kind is TokenKind::DotParen                     = ".(".to_string ()
  | kind is TokenKind::DotPlus                      = ".+".to_string ()
  | kind is TokenKind::DotMinus                     = ".-".to_string ()
  | kind is TokenKind::DotStar                      = ".*".to_string ()
  | kind is TokenKind::DotSlash                     = "./".to_string ()
  | kind is TokenKind::DotPercent                   = ".%".to_string ()
  | kind is TokenKind::AmpColon                     = "&:".to_string ()
  | kind is TokenKind::Backslash                    = "\\".to_string ()
  | kind is TokenKind::Dollar                       = "$".to_string ()
  | kind is TokenKind::At                           = "@".to_string ()
  | kind is TokenKind::AtAt                         = "@@".to_string ()
  | kind is TokenKind::ColonEq                      = ":=".to_string ()
  | kind is TokenKind::Minus                        = "-".to_string ()
  | kind is TokenKind::Slash                        = "/".to_string ()
  | kind is TokenKind::Percent                      = "%".to_string ()
  | kind is TokenKind::PlusEq                       = "+=".to_string ()
  | kind is TokenKind::MinusEq                      = "-=".to_string ()
  | kind is TokenKind::StarEq                       = "*=".to_string ()
  | kind is TokenKind::SlashEq                      = "/=".to_string ()
  | kind is TokenKind::PercentEq                    = "%=".to_string ()
  | kind is TokenKind::CaretEq                      = "^=".to_string ()
  | kind is TokenKind::AmpEq                        = "&=".to_string ()
  | kind is TokenKind::OrEq                         = "|=".to_string ()
  | kind is TokenKind::ShlEq                        = "<<=".to_string ()
  | kind is TokenKind::ShrEq                        = ">>=".to_string ()
  | kind is TokenKind::EqEq                         = "==".to_string ()
  | kind is TokenKind::Ne                           = "!=".to_string ()
  | kind is TokenKind::Le                           = "<=".to_string ()
  | kind is TokenKind::Ge                           = ">=".to_string ()
  | kind is TokenKind::AndAnd                       = "&&".to_string ()
  | kind is TokenKind::OrOr                         = "||".to_string ()
  | kind is TokenKind::Or                           = "|".to_string ()
  | kind is TokenKind::Caret                        = "^".to_string ()
  | kind is TokenKind::Tilde                        = "~".to_string ()
  | kind is TokenKind::Shl                          = "<<".to_string ()
  | kind is TokenKind::UserOp text                  = text.clone ()
  | kind is TokenKind::Superscript text             = text.clone ()
  | kind is TokenKind::MiddleDot                    = "·".to_string ()
  | kind is other                                   = format! \-> "{other | ?}"

test "respells the tokens a type can contain"
  assert_eq! \-> token_text $ &TokenKind::Ident ("Vec".into ()) \-> "Vec"
  assert_eq! \-> token_text $ &TokenKind::Lt \-> "<"
  assert_eq! \-> token_text $ &TokenKind::Shr \-> ">>"
  assert_eq! \-> token_text $ &TokenKind::Compose \-> ">>>"
  assert_eq! \-> token_text $ &TokenKind::Amp \-> "&"
  assert_eq! \-> token_text $ &TokenKind::Kw voltaic_lexer::Keyword::Mut \-> "mut"
  assert_eq! \-> token_text $ &TokenKind::Label ("a".into ()) \-> "'a"

test "respells every operator the lexer produces"
  const SOURCE : &str = "... ..= ??= >>> <<< .. .( .+ .- .* ./ .% ?? |> &: :: := -> <- => == != <= >= && || += -= *= /= %= ^= &= |= <<= >>= << >> ( ) [ ] {{ }} @@ @ ? : \\\\ $ , . ; = + - * / % < > ! & | ^ ~"
  @voltaic::allow unwrap
  toks = (voltaic_lexer::lex SOURCE).expect "the operator source should lex"
  mut checked = 0
  mut it = (&toks).into_iter ()
  loop
    Some tok = it.next () else break
    skip =
      | tok.kind is TokenKind::Newline or TokenKind::Indent or TokenKind::Dedent or TokenKind::Eof = true
      | _                                                                                          = false
    | skip =
      continue
    slice   = &SOURCE[tok.span.0..tok.span.1]
    spelled = token_text $ &tok.kind
    assert_eq! \-> spelled.as_str () \-> slice \-> "{tok.kind | ?} respells as `{spelled}` but its source is `{slice}` — an unlisted token answers with its own Debug name, which reaches generated Rust"
    checked += 1
  assert! \-> checked > 50 \-> "only {checked} operators were checked, so this test is not reading the source it thinks it is"

pub(crate) unbrace : &str -> String
unbrace raw = (raw.replace "{{{{" "{{").replace "}}}}" "}}"

pub(crate) names_given : &Parser -> bool
names_given p = p.check (&TokenKind::Kw Keyword::Given)

pub(crate) reserved_given : &Parser -> ParseError
reserved_given p = ParseError::with_help Code::ReservedWord "`given` is reserved for constraint clauses and cannot be a name" "`given` introduces the constraints of a signature or an instance (`f : a -> a given Show a`), so it cannot name a binding, a parameter or a function. Pick another name, such as `given_value` or `granted`" (p.peek_span ())
```
