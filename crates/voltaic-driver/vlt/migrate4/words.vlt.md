# Writing `and`, `or` and `not`

[#506](<../../../../docs/139 - Voltaic 4 Tokens.md#34-the-migrator-rewrite-migrate4words>)
spells Rust's boolean operators as words: `&&` is `and`, `||` is `or`, and prefix `!` is
`not`, at the same rungs and building the same nodes, so the Rust is byte-identical by
construction. This page is the `words` rewrite, second in
[doc 139 §8](<../../../../docs/139 - Voltaic 4 Tokens.md#8-the-rewrite-registry-entries>)'s
order. It is gated `Identical`, strictly: nothing in it needs the parenthesis allowance.

It works in the design's three steps, on the file's tokens:

1. A name `and` or `not` that is not an operator is refused, naming its line. 4.0 reserves
   both words, and the rename is manual: the emitter writes a renamed `r#not` as `r#not`,
   so no spelling of the rename keeps the Rust byte-identical (doc 139 §10 R7, checked).
2. A `||` whose left operand ends in a pattern test brackets the test, because after `is`
   an `or` continues the pattern: `head is None || s > 2` becomes `(head is None) or s > 2`.
   The emitter unwraps a bracketed test, so the brackets do not reach the Rust.
3. Every `&&` between operands becomes `and`, every `||` becomes `or`, and every prefix `!`
   becomes `not`, with a space when the operand was glued to it, so `!!x` is `not not x`.

A `!` glued after a name is a macro call and is left for `macro_call`, and so is one glued
after a keyword, which is a method named for it, `s.with!` (`tests/probes/gaps/g19`), or
4.0's no-argument call of it; `data !Copy` is a
declaration marker, and `!=` is one token. A `&&` glued to what follows it is a double
borrow, which the formatter never writes for a conjunction. Interpolations are rewritten
too: their tokens carry offsets into the file, so they are edited in place like the rest.

```voltaic
import std.path.Path

import voltaic_lexer.{Keyword, StrPart, Token, TokenKind}

import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub WORDS : Rewrite = Rewrite
  name: "words"
  ticket: 506
  reads: Reads.Syntax
  gate: GateShape.Identical
  admits: &[]
  run: rewrite

type Edit = (usize, usize, String)

rewrite : &Path -> &str -> Result Rewritten Refusal
rewrite _path text =
  | voltaic_lexer.lex text is Ok tokens =
    | named_word tokens.as_slice! is Some at = Err (Refusal
      line: Some $ line_at text at
      reason: "manual: a name is spelled `and` or `not`, which 4.0 reserves: rename it by hand, since the emitter writes a raw `r#not` as `r#not` and no rename keeps the Rust byte-identical".to_string!)
    | _                                      =
      mut edits : Vec Edit = Vec.new!
      collect tokens.as_slice! $ edits
      Ok (Rewritten text: (applied text edits) renames: Vec.new! dropped: Vec.new! manual: Vec.new!)
  | _                                   = Err (Refusal line: None reason: "the file does not lex, so its operators cannot be found".to_string!)

line_at : &str -> usize -> usize
line_at text at = ((text.split_at at).0.matches '\n').count! + 1
```

`named_word` finds a name `and` or `not` that is not already an operator, in the tokens and
in every interpolation's tokens. A word is an operator when something that can start an
operand follows it on its line, which is the window's reading of the parser
([`expr`](../../../voltaic-parser/vlt/expr.vlt.md)'s `word_ahead`); a member or path segment
after `.` or `::` is neither.

```voltaic
named_word : &[Token] -> Option usize
named_word toks = 'done
  at = 0
  loop
    t         = toks.get at
    after_dot = at > 0 and (toks[at - 1].kind == TokenKind.Dot or toks[at - 1].kind == TokenKind.ColonColon)
    | &t.kind is TokenKind.Ident text and (text == "and" or text == "not") and not after_dot and not operates (toks.get (at + 1)) =
      break 'done Some t.span.0
    | &t.kind is TokenKind.Str { parts, .. } and interpolated_word parts is Some found                                            =
      break 'done Some found
    | _                                                                                                                           = ()
    at += 1

interpolated_word : &[StrPart] -> Option usize
interpolated_word parts = 'done
  mut it = parts.iter!
  loop
    part = it.next!
    | part is StrPart.Interp { tokens, .. } and named_word tokens.as_slice! is Some found =
      break 'done Some found
    | _                                                                                   = ()

operates : Option (&Token) -> bool
operates (Some next) = not (next.kind is TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent or TokenKind.Eof or TokenKind.Eq or TokenKind.ColonEq or TokenKind.RParen or TokenKind.RBracket or TokenKind.RBrace or TokenKind.Comma or TokenKind.Colon or TokenKind.Dot or TokenKind.Semi)
operates None        = false
```

`collect` plans the edits of steps 2 and 3 over one run of tokens, recursing into
interpolations. `conjoins` tells a `&&` between operands from a double borrow, `negates`
a prefix `!` from a macro's or a `!Copy`, and `negation` writes `not` with the space a
glued operand needs.

```voltaic
collect : &[Token] -> &mut Vec Edit -> ()
collect toks edits =
  at = 0
  loop
    Some t = toks.get at else break
    | &t.kind is TokenKind.Str { parts, .. }          =
      it = parts.iter!
      loop
        Some part = it.next! else break
        | part is StrPart.Interp { tokens, .. } = collect tokens.as_slice! edits
        | _                                     = ()
    | t.kind == TokenKind.OrOr                        =
      bracket_test toks at edits
      edits.push (t.span.0, t.span.1, "or".to_string!)
    | t.kind == TokenKind.AndAnd and conjoins toks at = edits.push (t.span.0, t.span.1, "and".to_string!)
    | t.kind == TokenKind.Bang and negates toks at    = edits.push (t.span.0, t.span.1, negation toks at)
    | _                                               = ()
    at += 1

conjoins : &[Token] -> usize -> bool
conjoins toks at = toks[at].ws_before and (toks.get (at + 1)).is_some_and (next -> next.ws_before)

negates : &[Token] -> usize -> bool
negates toks at =
  bang  = &toks[at]
  named = at > 0 and &toks[at - 1].kind is TokenKind.Ident _ or TokenKind.Kw _ and toks[at - 1].span.1 == bang.span.0
  copy  = (toks.get (at + 1)).is_some_and (next -> next.kind == TokenKind.Ident "Copy".to_string!)
  not named and not copy

negation : &[Token] -> usize -> String
negation toks at =
  | (toks.get (at + 1)).is_some_and (next -> next.span.0 == toks[at].span.1) = "not ".to_string!
  | _                                                                        = "not".to_string!
```

`bracket_test` is step 2. From a `||` it walks back over the left operand at bracket depth
zero to the token that bounds it: a `&&` or `||`, an opening bracket, a line's start, or a
token that opens a slot. When that stretch holds an `is`, the stretch is the test, and it is
bracketed. A `&&` bounds it because `and` does not continue a pattern, so
`a && x is A || b` brackets only `x is A`.

```voltaic
bracket_test : &[Token] -> usize -> &mut Vec Edit -> ()
bracket_test toks at edits =
  depth : usize = 0
  tested        = false
  first         = at
  i             = at
  loop
    | i == 0 =
      break
    t = &toks[i - 1]
    | t.kind is TokenKind.RParen or TokenKind.RBracket or TokenKind.RBrace                =
      depth += 1
    | t.kind is TokenKind.LParen or TokenKind.LBracket or TokenKind.LBrace and depth == 0 =
      break
    | t.kind is TokenKind.LParen or TokenKind.LBracket or TokenKind.LBrace                =
      depth -= 1
    | depth == 0 and bounds_an_operand t                                                  =
      break
    | depth == 0 and t.kind == TokenKind.Kw Keyword.Is                                    =
      tested = true
    | _                                                                                   = ()
    i -= 1
    first = i
  | tested and first < at =
    edits.push (toks[first].span.0, toks[first].span.0, "(".to_string!)
    edits.push (toks[at - 1].span.1, toks[at - 1].span.1, ")".to_string!)

bounds_an_operand : &Token -> bool
bounds_an_operand t =
  | t.kind is TokenKind.AndAnd or TokenKind.OrOr or TokenKind.Eq or TokenKind.ColonEq or TokenKind.Comma or TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent or TokenKind.Dollar or TokenKind.Arrow or TokenKind.Semi = true
  | t.kind is TokenKind.Kw (Keyword.Else or Keyword.Return or Keyword.Break)                                                                                                                                                   = true
  | _                                                                                                                                                                                                                          = false
```

`applied` makes the edits, latest first so none moves another; at one offset a replacement
goes before an insertion, so an inserted `(` lands in front of a rewritten `not`.

```voltaic
applied : &str -> Vec Edit -> String
applied text edits =
  sorted = edits
  sorted.sort_by_key (edit -> std.cmp.Reverse (edit.0, edit.1))
  out = text.to_string!
  it = sorted.into_iter!
  loop
    Some edit = it.next! else break
    out.replace_range (edit.0..edit.1) edit.2.as_str!
  out
```
