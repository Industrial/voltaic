# Errors and entry points

`ParseError` is one parse failure: a diagnostic code, a message, a span and optional help.
`ParseError::expected`, `ParseError::with` and `ParseError::with_help` build one.
`ParseFailure` is what the source-level entry points return, a lexical error or the parse
errors.

```voltaic
import voltaic_diag.Span

@derive Debug Clone PartialEq Eq
pub data ParseError
  pub code    Code
  pub message String
  pub span    Span
  pub help    (Option String)

pub(crate) ParseError.expected : impl Into String -> Span -> Self
ParseError.expected message span = ParseError code: Code.ExpectedToken message: message.into! span: span help: None

pub(crate) ParseError.r#with : Code -> impl Into String -> Span -> Self
ParseError.r#with code message span = ParseError code: code message: message.into! span: span help: None

pub(crate) ParseError.with_help : Code -> impl Into String -> impl Into String -> Span -> Self
ParseError.with_help code message help span = ParseError
  code: code
  message: message.into!
  span: span
  help: Some $ help.into!

@derive Debug Clone PartialEq Eq
pub data ParseFailure
  = Lex LexError
  | Parse (Vec ParseError)
```

`MAX_NESTING` bounds bracket depth, which `nesting_depth` measures before parsing, so deep
input is a diagnostic rather than a stack overflow.

```voltaic
pub MAX_NESTING : usize = 16

pub(crate) nesting_depth : &[Token] -> usize
nesting_depth toks =
  depth : usize   = 0
  deepest : usize = 0
  it = toks.into_iter!
  loop
    Some token = it.next! else break
    | token.kind is TokenKind.LParen or TokenKind.LBracket or TokenKind.LBrace =
      depth += 1
      deepest = deepest.max depth
    | token.kind is TokenKind.RParen or TokenKind.RBracket or TokenKind.RBrace =
      depth = depth.saturating_sub 1
    | _                                                                        = ()
  deepest
```

`reserved_prefix_uses` refuses every name beginning `__vlt_`, the prefix of generated names.
`retired_self_uses` refuses `self` outside an import path, since the receiver is implicit,
and `self_keyworded` turns `self` back into the keyword for the legacy entry points.

```voltaic
pub(crate) reserved_prefix_uses : &[Token] -> Vec ParseError
reserved_prefix_uses toks =
  found = Vec.new!
  it = toks.into_iter!
  loop
    Some token = it.next! else break
    name =
      | &token.kind is TokenKind.Ident text = Some text
      | &token.kind is TokenKind.Label text = Some text
      | _                                   = None
    | name is Some text and text.starts_with "__vlt_" = found.push $ ParseError.with_help Code.ReservedIdentifier (format "`{text}` begins with `__vlt_`, which is reserved for the names the compiler generates") "rename it: the emitted Rust holds generated names with this prefix, and a hand-written one can collide with them" token.span
  found

pub(crate) names_self : &Token -> bool
names_self token =
  | &token.kind is TokenKind.Ident text = text.as_str! == "self"
  | _                                   = false

pub(crate) retired_self_uses : &[Token] -> Vec ParseError
retired_self_uses toks =
  found         = Vec.new!
  importing     = false
  index : usize = 0
  loop
    Some token = toks.get index else break
    path_head = (toks.get (index + 1)).is_some_and (n -> n.kind == TokenKind.ColonColon)
    | token.kind == TokenKind.Kw Keyword.Import                                                =
      importing = true
    | token.kind is TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent or TokenKind.Eof =
      importing = false
    | &token.kind is TokenKind.Str { parts, .. }                                               =
      holes = parts.iter!
      loop
        Some part = holes.next! else break
        | part is StrPart.Interp { tokens, .. } = found.extend (retired_self_uses tokens)
    | names_self token and not importing and not path_head                                     = found.push $ ParseError.with_help Code.RetiredSpelling "`self` is no longer a keyword" "the receiver is implicit. A member reads its fields by name and the whole receiver as `it`; a signature writes the receiver as its type, `Self`, `&Self`, `&mut Self` or `mut Self`; a receiver equation names it `it`, as in `area (it Square) = …`. `voltaic migrate` respells it. Industrial/voltaic#320 deleted the keyword: one receiver, one spelling" token.span
    index += 1
  found

pub(crate) self_keyworded : &[Token] -> Vec Token
self_keyworded toks =
  out : Vec Token = Vec.new!
  walk = toks.iter!
  loop
    Some token = walk.next! else break
    mut shown = token.clone!
    | names_self token                            =
      shown.kind = TokenKind.Kw Keyword.SelfValue
    | &token.kind is TokenKind.Str { parts, raw } =
      shown.kind = TokenKind.Str
        parts: self_keyworded_parts parts
        raw: raw.clone!
    out.push shown
  out

self_keyworded_parts : &[StrPart] -> Vec StrPart
self_keyworded_parts parts =
  out : Vec StrPart = Vec.new!
  walk = parts.iter!
  loop
    Some part = walk.next! else break
    | part is StrPart.Interp { tokens, spec } = out.push $ StrPart.Interp tokens: (self_keyworded tokens) spec: spec.clone!
    | _                                       = out.push $ part.clone!
  out
```

`contextual_keywords` gives each contextual word its keyword where its neighbours say it
spells the construct, and leaves it a name everywhere else
([doc 141 §9](<../../../docs/141 - Names, Records and Declarations.md#9-the-proposed-final-keyword-list-for-527>)).
The lexer hands every one of them over as an identifier (`Keyword::contextual`), and this is
the only place that decides, so the parser and `retired`'s refusals read the same words.

A word is a name after `.`, `::` or `@`, and before a token that can only follow a name:
`=`, `:`, `,`, a closing bracket, `.`, a binary operator, or a glued `!`. At the end of a
line it is a name too, except `continue` and `return`, which stand alone, and `async` and
`move`, which open a block under them. `fn` is the keyword only before `(`, `as` only
after an operand, and the declaration words `instance`, `newtype`, `errors`, `union`
and `static` only at the start of a line or after `pub` or `unsafe`; `union` and `static`
only at the left margin, so a field may be called either.

The words #524 and #525 retired read as their construct only where it can stand
([doc 141 §5](<../../../docs/141 - Names, Records and Declarations.md#5-524--union-extern-static-move-to-the-rust-block-and-unsafe-q18>),
[§6.1](<../../../docs/141 - Names, Records and Declarations.md#61-the-40-spelling>)).
`extern` is the export marker only before its ABI string. `unsafe` is the 3.x construct
only where one began: before an indented block, before `class`, `instance` or `extern`, and
after the spaced `:`, `=>`, `const` or `async` of a signature. `impl` and `dyn` begin a
type, so each is the keyword after a token a type follows (a spaced `:`, `->`, `&`, `mut`,
a lifetime, `(`, `<`, `,`, `[`, `+`, `=>`) or before a capitalised name, `Self`, a
lifetime or `for`, and a name everywhere else, as in `scaled dyn impl` and the label's
value in `Cell union: impl`.

```voltaic
pub contextual_keywords : &[Token] -> Vec Token
contextual_keywords toks =
  out : Vec Token = Vec.new!
  at : usize      = 0
  depth : usize   = 0
  loop
    Some token = toks.get at else break
    mut shown = token.clone!
    before =
      | at == 0 = None
      | _       = toks.get (at - 1)
    after = toks.get (at + 1)
    | &token.kind is TokenKind.Ident text and Keyword.contextual text is Some word and reads_as_keyword word before after (toks.get (at + 2)) (depth == 0) =
      shown.kind = TokenKind.Kw word
    | &token.kind is TokenKind.Str { parts, raw }                                                                                                          =
      shown.kind = TokenKind.Str
        parts: contextual_parts parts
        raw: raw.clone!
    | token.kind == TokenKind.Indent                                                                                                                       =
      depth += 1
    | token.kind == TokenKind.Dedent                                                                                                                       =
      depth = depth.saturating_sub 1
    | _                                                                                                                                                    = ()
    out.push shown
    at += 1
  out

contextual_parts : &[StrPart] -> Vec StrPart
contextual_parts parts =
  out : Vec StrPart = Vec.new!
  walk = parts.iter!
  loop
    Some part = walk.next! else break
    | part is StrPart.Interp { tokens, spec } = out.push $ StrPart.Interp tokens: (contextual_keywords tokens) spec: spec.clone!
    | _                                       = out.push $ part.clone!
  out

reads_as_keyword : Keyword -> Option (&Token) -> Option (&Token) -> Option (&Token) -> bool -> bool
reads_as_keyword word before after beyond margin =
  member     = before.is_some_and (b -> b.kind is TokenKind.Dot or TokenKind.ColonColon or TokenKind.At or TokenKind.AtAt)
  line_start = before.is_none! or before.is_some_and heads_a_declaration
  loose_as   = word == Keyword.As and not before.is_some_and (b -> ends_an_operand $ &b.kind)
  stray      = declaration_word word and not line_start
  indented   = word is Keyword.Union or Keyword.Static and not margin
  | member or loose_as or stray or indented = false
  | word == Keyword.Fn                      = after.is_some_and (n -> n.kind == TokenKind.LParen)
  | word == Keyword.Extern                  = after.is_some_and (n -> n.kind is TokenKind.Str { .. })
  | word == Keyword.Unsafe                  = unsafe_construct before after beyond
  | word is Keyword.Impl or Keyword.Dyn     = after.is_some_and (n -> not ends_a_name word n) and (before.is_some_and type_follows or after.is_some_and begins_a_bound)
  | _                                       = after.is_some_and (n -> not ends_a_name word n)

unsafe_construct : Option (&Token) -> Option (&Token) -> Option (&Token) -> bool
unsafe_construct before after beyond =
  indents = beyond.is_some_and (n -> n.kind == TokenKind.Indent)
  block   = after.is_some_and (n -> n.kind == TokenKind.Indent or n.kind == TokenKind.Newline and indents)
  heads   = after.is_some_and (n -> n.kind == TokenKind.Kw Keyword.Class or spelled n (&["instance", "extern"]))
  typed   = before.is_some_and (b -> ascribes b or b.kind == TokenKind.FatArrow or spelled b (&["const", "async"]))
  block or heads or typed

type_follows : &Token -> bool
type_follows b =
  opens = b.kind is TokenKind.Arrow or TokenKind.FatArrow or TokenKind.Amp or TokenKind.Label _ or TokenKind.LParen or TokenKind.Lt or TokenKind.Comma or TokenKind.LBracket or TokenKind.Plus
  opens or ascribes b or spelled b (&["mut"])

ascribes : &Token -> bool
ascribes b = b.kind == TokenKind.Colon and b.ws_before

begins_a_bound : &Token -> bool
begins_a_bound n =
  | n.kind is TokenKind.Kw (Keyword.SelfType) or TokenKind.Label _ = true
  | &n.kind is TokenKind.Ident text                                = text == "for" or text.chars!.next!.is_some_and (c -> c.is_uppercase!)
  | _                                                              = false

spelled : &Token -> &[&str] -> bool
spelled t words =
  | &t.kind is TokenKind.Ident text = words.contains (&text.as_str!)
  | _                               = false

declaration_word : Keyword -> bool
declaration_word word = word is Keyword.Instance or Keyword.Newtype or Keyword.Errors or Keyword.Union or Keyword.Static

heads_a_declaration : &Token -> bool
heads_a_declaration b =
  | b.kind is TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent or TokenKind.RParen = true
  | b.kind == TokenKind.Kw Keyword.Pub                                                      = true
  | &b.kind is TokenKind.Ident text                                                         = text.as_str! is "unsafe" or "pub"
  | _                                                                                       = false

ends_an_operand : &TokenKind -> bool
ends_an_operand kind =
  | kind is TokenKind.Ident _ or TokenKind.Int _ or TokenKind.Float _ or TokenKind.Str { .. } or TokenKind.RawStr { .. } or TokenKind.Char _ or TokenKind.Byte _ = true
  | kind is TokenKind.RParen or TokenKind.RBracket or TokenKind.RBrace or TokenKind.Question or TokenKind.Bang                                                   = true
  | kind is TokenKind.Kw (Keyword.SelfType or Keyword.True or Keyword.False)                                                                                     = true
  | _                                                                                                                                                            = false

ends_a_name : Keyword -> &Token -> bool
ends_a_name word n =
  | n.kind is TokenKind.Newline or TokenKind.Dedent or TokenKind.Eof                                                                                   = not (word is Keyword.Continue or Keyword.Return or Keyword.Async or Keyword.Move)
  | n.kind is TokenKind.Bang                                                                                                                           = not n.ws_before
  | n.kind is TokenKind.Eq or TokenKind.ColonEq or TokenKind.Colon or TokenKind.Comma or TokenKind.Semi or TokenKind.Dot or TokenKind.Question         = true
  | n.kind is TokenKind.RParen or TokenKind.RBracket or TokenKind.RBrace or TokenKind.FatArrow or TokenKind.Dollar                                     = true
  | n.kind is TokenKind.EqEq or TokenKind.Ne or TokenKind.Le or TokenKind.Ge or TokenKind.Gt or TokenKind.Plus or TokenKind.Slash or TokenKind.Percent = true
  | n.kind is TokenKind.Caret or TokenKind.OrOr or TokenKind.AndAnd or TokenKind.Shr or TokenKind.DotDot or TokenKind.DotDotEq                         = true
  | n.kind is TokenKind.ComposeBack or TokenKind.Coalesce or TokenKind.CoalesceEq or TokenKind.PlusEq or TokenKind.MinusEq or TokenKind.StarEq         = true
  | n.kind is TokenKind.SlashEq or TokenKind.PercentEq or TokenKind.CaretEq or TokenKind.AmpEq or TokenKind.OrEq or TokenKind.ShlEq or TokenKind.ShrEq = true
  | _                                                                                                                                                  = false
```

`binary_power` gives each binary operator token its `BinaryOp` and its left and right
binding powers, and `above_bitor` is the power just above `|`. `PREFIX_POWER` binds a prefix
operator tighter than any binary one.

```voltaic
pub(crate) above_bitor : u8
above_bitor =
  found = .expect "`|` is in the precedence table" $ binary_power $ &TokenKind.Or
  found.1 + 1

pub(crate) binary_power : &TokenKind -> Option (BinaryOp, u8, u8)
binary_power kind = 'done
  op =
    | kind is TokenKind.Kw (Keyword.Else) = BinaryOp.Else
    | kind is TokenKind.DotDot            = BinaryOp.Range
    | kind is TokenKind.DotDotEq          = BinaryOp.RangeInclusive
    | kind is TokenKind.OrOr              = BinaryOp.Or
    | kind is TokenKind.AndAnd            = BinaryOp.And
    | kind is TokenKind.EqEq              = BinaryOp.Eq
    | kind is TokenKind.Ne                = BinaryOp.Ne
    | kind is TokenKind.Lt                = BinaryOp.Lt
    | kind is TokenKind.Gt                = BinaryOp.Gt
    | kind is TokenKind.Le                = BinaryOp.Le
    | kind is TokenKind.Ge                = BinaryOp.Ge
    | kind is TokenKind.Or                = BinaryOp.BitOr
    | kind is TokenKind.Caret             = BinaryOp.BitXor
    | kind is TokenKind.Amp               = BinaryOp.BitAnd
    | kind is TokenKind.Shl               = BinaryOp.Shl
    | kind is TokenKind.Shr               = BinaryOp.Shr
    | kind is TokenKind.Plus              = BinaryOp.Add
    | kind is TokenKind.Minus             = BinaryOp.Sub
    | kind is TokenKind.Star              = BinaryOp.Mul
    | kind is TokenKind.Slash             = BinaryOp.Div
    | kind is TokenKind.Percent           = BinaryOp.Rem
    | kind is TokenKind.DotPlus           = BinaryOp.BroadcastAdd
    | kind is TokenKind.DotMinus          = BinaryOp.BroadcastSub
    | kind is TokenKind.DotStar           = BinaryOp.BroadcastMul
    | kind is TokenKind.DotSlash          = BinaryOp.BroadcastDiv
    | _                                   =
      break 'done None
  left = op.power!
  Some (op, left, left + 1)

@cfg test
power : TokenKind -> u8
power kind = ((binary_power $ &kind).expect "should have a precedence").1

test "precedence follows rust"
  assert $ power TokenKind.Star > power TokenKind.Plus
  assert $ power TokenKind.Plus > power TokenKind.Shl
  assert $ power TokenKind.Shl > power TokenKind.Amp
  assert $ power TokenKind.Amp > power TokenKind.Caret
  assert $ power TokenKind.Caret > power TokenKind.Or
  assert $ power TokenKind.Or > power TokenKind.EqEq
  assert $ power TokenKind.EqEq > power TokenKind.AndAnd
  assert $ power TokenKind.AndAnd > power TokenKind.OrOr

test "unary and postfix bind tighter than any binary"
  assert $ crate.support.PREFIX_POWER > power TokenKind.Star

test "binary operators are left associative"
  it = [TokenKind.Plus, TokenKind.Star, TokenKind.OrOr].into_iter!
  loop
    Some kind = it.next! else break
    rung = .expect "should have a precedence" $ binary_power $ &kind
    assert_eq rung.2 (rung.1 + 1) "{kind | ?} should be left-associative"

test "a non operator has no precedence"
  assert $ (binary_power $ &TokenKind.Ident "x".into!).is_none!
  assert $ (binary_power $ &TokenKind.Newline).is_none!

test "the powers come from the operator"
  it = [TokenKind.OrOr, TokenKind.EqEq, TokenKind.Plus, TokenKind.Percent].into_iter!
  loop
    Some kind = it.next! else break
    rung = .expect "should have a precedence" $ binary_power $ &kind
    assert_eq rung.1 rung.0.power! "{kind | ?} reports a power of its own"
    assert_eq rung.2 (rung.0.power! + 1)

test "maps tokens to their operators"
  assert_eq ((binary_power $ &TokenKind.Plus).map (pair -> pair.0)) (Some BinaryOp.Add)
  assert_eq ((binary_power $ &TokenKind.DotDot).map (pair -> pair.0)) (Some BinaryOp.Range) "`..` is exclusive (doc 03 §4.2)"

pub(crate) const PREFIX_POWER : u8 = 25
```

A contextual word read as its construct where the grammar wanted a name is `VLT0114`
naming the word, not the generic error the rule that failed would report. `word_as_name`
builds it, and `word_named` turns one of the four generic `expected …` errors into it when
the error stands on such a word, or on a name after one that opens its line, as in
`unsafe x = 1`. Every more specific error is kept as it is, and so is `expected an
expression` on the word itself: in `\x -> return x` the word was meant as its construct,
and the construct is what cannot stand there.

```voltaic
pub(crate) word_as_name : Keyword -> Span -> ParseError
word_as_name word span =
  spelled = word.text!
  ParseError.with_help Code.ReservedWord (format "`{spelled}` reads as a keyword here, so it cannot be a name in this position") (format "`{spelled}` left the keyword list in Voltaic 4 and is an ordinary name except directly before what its construct takes: rename it here, or write it where a name is plainly meant, as in `{spelled} = …` or `x.{spelled}`") span

pub(crate) word_named : &[Token] -> ParseError -> ParseError
word_named toks e =
  generic = e.code is Code.ExpectedToken or Code.ExpectedExpression or Code.ExpectedName or Code.ExpectedType
  at      = toks.iter!.position (t -> t.span.0 == e.span.0)
  on_word = at.is_some_and (i -> (contextual_word $ &toks[i]).is_some!)
  meant   = on_word and e.code == Code.ExpectedExpression
  found   = at.and_then (i -> contextual_at toks i)
  | generic and not meant and found is Some (word, span) = word_as_name word span
  | _                                                    = e

contextual_at : &[Token] -> usize -> Option (Keyword, Span)
contextual_at toks i =
  | contextual_word (&toks[i]) is Some word = Some (word, toks[i].span)
  | i == 0                                  = None
  | _                                       =
    named = &toks[i].kind is TokenKind.Ident _
    opens = i == 1 or toks[i - 2].kind is TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent
    | named and opens = (contextual_word $ &toks[i - 1]).map (word -> (word, toks[i - 1].span))
    | _               = None

contextual_word : &Token -> Option Keyword
contextual_word token =
  | &token.kind is TokenKind.Kw word and (Keyword.from_text word.text!).is_none! = Some $ *word
  | _                                                                            = None
```

`parse` refuses input that nests brackets past `MAX_NESTING` or uses a reserved
`__vlt_` name or the retired `self` keyword, then runs a `Parser`. `parse_seeded` starts
it knowing the units another file declares, which this file imports (#530).
`parse_legacy` parses the older `data` spelling, for `voltaic migrate`.

```voltaic
pub parse : &[Token] -> usize -> Result Program (Vec ParseError)
parse toks src_len = ~parse_seeded toks src_len $ &[]

pub parse_seeded : &[Token] -> usize -> &[(String, voltaic_ast.Dimension)] -> Result Program (Vec ParseError)
parse_seeded toks src_len seeds =
  deepest = nesting_depth toks
  | deepest > MAX_NESTING =
    message = format "this input nests brackets {deepest} deep, and the limit is {MAX_NESTING}: deeper than that overflows the parser's stack"
    Err $ vec (ParseError code: Code.NestingTooDeep message: message span: (0, 0) help: None)
  | _                     =
    mut reserved = reserved_prefix_uses toks
    reserved.extend (retired_self_uses toks)
    | not reserved.is_empty! = Err reserved
    | _                      =
      worded     = contextual_keywords toks
      mut parser = crate.parser.Parser.new $ &worded
      parser.units = crate.unit.UnitTable.seeded seeds
      ~parser.run src_len

pub parse_legacy : &[Token] -> usize -> Result Program (Vec ParseError)
parse_legacy toks src_len =
  worded     = contextual_keywords toks
  mut parser = crate.parser.Parser.new $ &worded
  parser.legacy_data = true
  ~parser.run src_len
```

The three entry points lex the source and parse it: `parse_source` is the one every stage
uses, reading the file's edition through [`edition`](edition.vlt.md),
`parse_source_accepting_self` also accepts `self`, and `parse_source_legacy` adds the
older `data` spelling.

```voltaic
pub parse_source_legacy : &str -> Result Program ParseFailure
parse_source_legacy src =
  lexed = (voltaic_lexer.lex src).map_err ParseFailure.Lex
  toks  = self_keyworded $ &lexed
  .map_err ParseFailure.Parse $ ~parse_legacy (&toks) src.len!

pub parse_source_accepting_self : &str -> Result Program ParseFailure
parse_source_accepting_self src =
  lexed = (voltaic_lexer.lex src).map_err ParseFailure.Lex
  toks  = self_keyworded $ &lexed
  .map_err ParseFailure.Parse $ ~parse toks src.len!

pub parse_source : &str -> Result Program ParseFailure
parse_source src = ~crate.edition.parse_in src voltaic_lexer.DEFAULT_EDITION
```
