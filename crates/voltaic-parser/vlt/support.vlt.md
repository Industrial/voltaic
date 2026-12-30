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
      mut parser = crate.parser.Parser.new toks
      parser.units = crate.unit.UnitTable.seeded seeds
      ~parser.run src_len

pub parse_legacy : &[Token] -> usize -> Result Program (Vec ParseError)
parse_legacy toks src_len =
  mut parser = crate.parser.Parser.new toks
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
