# Tokens

`Token` is one token: its kind, its span, whether whitespace came before it, whether it
opens a continuation line, the trivia above it, and a trailing comment on its line.

```voltaic
import crate.{Span, Trivia}

@derive Debug Clone PartialEq Eq
pub data Token
  pub kind       TokenKind
  pub span       Span
  pub ws_before  bool
  pub fresh_line bool
  pub leading    (Vec Trivia)
  pub trailing   (Option Trivia)
```

`TokenKind` is every kind of token. The groups are names and literals, the structural
tokens `Newline`, `Indent`, `Dedent` and `Eof`, the brackets and operators, and the tokens
that carry text taken whole: `RustBlock`, `MacroBody` and `Superscript`. A string carries
its parts as well as its raw text. `is_structural` picks out the layout tokens,
`ends_expression` the tokens an expression can end on (a call with no arguments, `f!`, among them since #509), and `continues_line` the tokens
after which the next line continues the expression.

```voltaic
@derive Debug Clone PartialEq Eq
pub data TokenKind
  = Ident String
  | Kw Keyword
  | Label String
  | UserOp String

  | Int String
  | Float String
  | Str
    parts (Vec StrPart)
    raw   String
  | RawStr
    text   String
    hashes usize
  | ByteStr String
  | CStr String
  | Char char
  | Byte u8

  | Newline
  | Indent
  | Dedent
  | Eof

  | LParen
  | RParen
  | LBracket
  | RBracket
  | LBrace
  | RBrace
  | Eq
  | Arrow
  | DrawArrow
  | FatArrow
  | Compose
  | ComposeBack
  | Coalesce
  | CoalesceEq
  | Question
  | DotDotDot
  | DotDot
  | DotDotEq
  | DotParen
  | DotPlus
  | DotMinus
  | DotStar
  | DotSlash
  | DotPercent
  | AmpColon
  | Backslash
  | RustBlock String
  | MacroBody
    open     char
    code     String
    indented bool
  | Dollar
  | At
  | AtAt
  | ColonColon
  | ColonEq
  | Colon
  | Comma
  | Dot
  | Semi
  | Plus
  | Minus
  | Star
  | Slash
  | Percent
  | PlusEq
  | MinusEq
  | StarEq
  | SlashEq
  | PercentEq
  | CaretEq
  | AmpEq
  | OrEq
  | ShlEq
  | ShrEq
  | EqEq
  | Ne
  | Lt
  | Gt
  | Le
  | Ge
  | AndAnd
  | OrOr
  | Bang
  | Amp
  | Or
  | Caret
  | Tilde
  | Shl
  | Shr
  | Superscript String
  | MiddleDot

  pub(crate) is_structural : bool
  is_structural =
    | it is Indent or Dedent or Newline = true
    | _                                   = false

  pub(crate) is_ident : bool
  is_ident =
    | it is Ident _ = true
    | _               = false

  pub(crate) ends_expression : bool
  ends_expression =
    | it is Ident _ or Int _ or Float _ or Str { .. } or RawStr { .. } or ByteStr _ or CStr _ or Char _ or Byte _ or RParen or RBracket or RBrace or Question or Bang = true
    | _                                                                                                                                                                 = false

  pub(crate) continues_line : bool
  continues_line =
    | it is ComposeBack or Comma or Plus or Minus or Slash or Percent or EqEq or Ne or Lt or Le or Ge or AndAnd or OrOr or Amp or Or or Caret or Shl or Coalesce or DotDot or DotDotEq = true
    | it is UserOp _                                                                                                                                                                   = true
    | _                                                                                                                                                                                  = false
```

`StrPart` is a piece of a string literal: text, or an interpolation with its tokens and
optional format spec.

```voltaic
@derive Debug Clone PartialEq Eq
pub data StrPart
  = Text String
  | Interp
    tokens (Vec Token)
    spec   (Option String)
```
