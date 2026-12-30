# Lambdas without the backslash

[#507](<../../../../docs/139 - Voltaic 4 Tokens.md#44-the-migrator-rewrite-migrate4lambda>)
drops the backslash that opens a lambda: `\x -> x * 2` is `x -> x * 2`, at the start of an
expression slot, and a typed parameter is bracketed, `(c : char) -> …`. The parser builds
the same `Expr::Lambda` from both spellings, so the emitter writes the same closure and the
rewrite is gated `Identical`, strictly. This page is the `lambda` rewrite, third in
[doc 139 §8](<../../../../docs/139 - Voltaic 4 Tokens.md#8-the-rewrite-registry-entries>)'s
order.

It runs after `macro_call` ([§2.2](<../../../../docs/139 - Voltaic 4 Tokens.md#22-order>)):
a 3.x macro's arguments open with `\->`, and deleting that backslash would leave
`name! -> a`, which nothing reads. So a file that still holds a `name! \->` call is refused
with that reason, which is also what pins the order in the fixtures. Rust's newline-less
`print!` is the one such call no rewrite will ever take, since neither 4.0 spelling writes
`print!`, and its refusal says so.

A typed tuple parameter, `\(a, b) : (i32, i32) ->`, is refused as manual: doc 139 §4.1
brackets a typed parameter and leaves a tuple bare, and no spelling the parser reads does
both. For every other backslash the rewrite deletes it, and where a parameter is typed without
brackets, `\c : char y ->`, it brackets the parameter and its type, `(c : char) y ->`.
A type there is one atom, as the 3.x parser reads it: an optional borrow, then a bracketed
group or a path. A 3.x lambda never stood as a juxtaposed argument, so none needs brackets
added. Interpolations are rewritten in place, as their tokens carry offsets into the file.

```voltaic
import std.path.Path

import voltaic_lexer.{Keyword, StrPart, Token, TokenKind}

import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub LAMBDA : Rewrite = Rewrite
  name: "lambda"
  ticket: 507
  reads: Reads.Syntax
  gate: GateShape.Identical
  admits: &[]
  run: rewrite

type Edit = (usize, usize, String)

rewrite : &Path -> &str -> Result Rewritten Refusal
rewrite _path text =
  | voltaic_lexer.lex text is Ok tokens =
    | macro_argument tokens.as_slice! is Some at and text[0..at].trim_end!.ends_with "print!" and not text[0..at].trim_end!.ends_with "eprint!" = Err (Refusal
      line: Some $ ((text.split_at at).0.matches '\n').count! + 1
      reason: "manual: Rust's newline-less `print! \\->` has no 4.0 spelling with the same Rust: `print` lowers to `println!` and `std.print` to `std::print!`; choose one by hand (doc 139 §7.1)".to_string!)
    | macro_argument tokens.as_slice! is Some at                                                                                                = Err (Refusal
      line: Some $ ((text.split_at at).0.matches '\n').count! + 1
      reason: "manual: a `name! \\->` macro call `macro_call` leaves (a multi-line argument, a verbatim body or a macro the file does not mark) is still here, and its `\\->` is not a lambda: `macro_call` runs before `lambda` (doc 139 §2.2)".to_string!)
    | typed_tuple tokens.as_slice! is Some at                                                                                                   = Err (Refusal
      line: Some $ ((text.split_at at).0.matches '\n').count! + 1
      reason: "manual: a typed tuple parameter, `\\(a, b) : (i32, i32) -> …`, has no 4.0 spelling: a typed parameter is bracketed and a tuple parameter is a bare pattern (doc 139 §4.1), and the parser reads no bracketed typed tuple; bind the tuple to a typed name, `(pair : (i32, i32)) -> …`, and take it apart in the body".to_string!)
    | _                                                                                                                                         =
      mut edits : Vec Edit = Vec.new!
      collect tokens.as_slice! $ edits
      Ok (Rewritten text: (applied text edits) renames: Vec.new! dropped: Vec.new! manual: Vec.new!)
  | _                                   = Err (Refusal line: None reason: "the file does not lex, so its lambdas cannot be found".to_string!)
```

`macro_argument` finds a backslash and arrow right after a `!` glued to a name, in the
tokens or an interpolation's. `collect` deletes each other backslash and brackets the
typed parameters after it, and `typed_parameters` walks one parameter list to its `->`.

```voltaic
macro_argument : &[Token] -> Option usize
macro_argument toks = 'done
  at = 2
  loop
    Some t = toks.get at else break
    | t.kind == TokenKind.Backslash and toks[at - 1].kind == TokenKind.Bang and &toks[at - 2].kind is TokenKind.Ident _ and toks[at - 2].span.1 == toks[at - 1].span.0 =
      break 'done Some t.span.0
    at += 1
  mut it = toks.iter!
  loop
    t = it.next!
    | &t.kind is TokenKind.Str { parts, .. } and interpolated_macro parts is Some found =
      break 'done Some found
    | _                                                                                 = ()

interpolated_macro : &[StrPart] -> Option usize
interpolated_macro parts = 'done
  mut it = parts.iter!
  loop
    part = it.next!
    | part is StrPart.Interp { tokens, .. } and macro_argument tokens.as_slice! is Some found =
      break 'done Some found
    | _                                                                                       = ()

collect : &[Token] -> &mut Vec Edit -> ()
collect toks edits =
  at = 0
  loop
    Some t = toks.get at else break
    | &t.kind is TokenKind.Str { parts, .. } =
      it = parts.iter!
      loop
        Some part = it.next! else break
        | part is StrPart.Interp { tokens, .. } = collect tokens.as_slice! edits
        | _                                     = ()
    | t.kind == TokenKind.Backslash          =
      edits.push (t.span.0, t.span.1, String.new!)
      typed_parameters toks (at + 1) edits
    | _                                      = ()
    at += 1

typed_parameters : &[Token] -> usize -> &mut Vec Edit -> ()
typed_parameters toks from edits =
  at = from
  loop
    Some t = toks.get at else break
    | t.kind is TokenKind.Arrow or TokenKind.Newline or TokenKind.Eof                                   =
      break
    | t.kind == TokenKind.LParen                                                                        =
      at = after_group toks at
    | &t.kind is TokenKind.Ident _ and (toks.get (at + 1)).is_some_and (n -> n.kind == TokenKind.Colon) =
      ends = type_end toks $ at + 2
      edits.push (t.span.0, t.span.0, "(".to_string!)
      edits.push (toks[ends - 1].span.1, toks[ends - 1].span.1, ")".to_string!)
      at = ends
    | _                                                                                                 = at += 1
```

`typed_tuple` finds a lambda whose parameter list holds a bracketed tuple followed by `:`, a
typed tuple, which has no 4.0 spelling. `type_end` is the index after the type atom that
starts at `from`, and `after_group` the index after the bracketed group that opens at `at`.

```voltaic
typed_tuple : &[Token] -> Option usize
typed_tuple toks = 'done
  at = 0
  loop
    Some t = toks.get at else break
    | t.kind == TokenKind.Backslash =
      mut i = at + 1
      loop
        Some p = toks.get i else break
        | p.kind is TokenKind.Arrow or TokenKind.Newline or TokenKind.Eof =
          break
        | p.kind == TokenKind.LParen                                      =
          i = after_group toks i
          | (toks.get i).is_some_and (n -> n.kind == TokenKind.Colon) =
            break 'done Some p.span.0
        | _                                                               = i += 1
    | _                             = ()
    at += 1
  None
```

```voltaic
type_end : &[Token] -> usize -> usize
type_end toks from = 'done
  at = from
  loop
    Some t = toks.get at else break 'done at
    | t.kind is TokenKind.Amp or TokenKind.AndAnd or TokenKind.Kw (Keyword.Mut) or TokenKind.Label _ =
      at += 1
    | _                                                                                              =
      break
  | toks.get at is Some t =
    | t.kind is TokenKind.LParen or TokenKind.LBracket = after_group toks at
    | _                                                =
      at += 1
      loop
        | not ((toks.get at).is_some_and (n -> n.kind == TokenKind.ColonColon)) =
          break
        at += 2
      at
  | _                     = at

after_group : &[Token] -> usize -> usize
after_group toks at = 'done
  depth : usize = 0
  i             = at
  loop
    Some t = toks.get i else break 'done i
    | t.kind is TokenKind.LParen or TokenKind.LBracket =
      depth += 1
    | t.kind is TokenKind.RParen or TokenKind.RBracket =
      depth -= 1
      | depth == 0 =
        break 'done i + 1
    | _                                                = ()
    i += 1
```

`applied` makes the edits, latest first so none moves another; at one offset a deletion
goes before an insertion, so a bracket opened where a backslash stood is kept.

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
