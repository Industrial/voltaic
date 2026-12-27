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
with that reason, which is also what pins the order in the fixtures.

For every other backslash the rewrite deletes it, and where a parameter is typed without
brackets, `\c : char y ->`, it brackets the parameter and its type, `(c : char) y ->`.
A type there is one atom, as the 3.x parser reads it: an optional borrow, then a bracketed
group or a path. A 3.x lambda never stood as a juxtaposed argument, so none needs brackets
added. Interpolations are rewritten in place, as their tokens carry offsets into the file.

```voltaic
import std::path::Path

import voltaic_lexer::{Keyword, StrPart, Token, TokenKind}

import crate::migrate4::page::{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub const LAMBDA : Rewrite = Rewrite {
  name = "lambda",
  ticket = 507,
  reads = Reads::Syntax,
  gate = GateShape::Identical,
  admits = &[],
  run = rewrite,
}

type Edit = (usize, usize, String)

rewrite : &Path -> &str -> Result Rewritten Refusal
rewrite _path text =
  Ok tokens = voltaic_lexer::lex text else return Err (Refusal {
    line = None,
    reason = "the file does not lex, so its lambdas cannot be found".to_string (),
  })
  | macro_argument (tokens.as_slice ()) is Some at =
    return Err (Refusal {
      line = Some $ ((text.split_at at).0.matches '\n').count () + 1,
      reason = "manual: a `name! \\->` macro call `macro_call` leaves (a multi-line argument, a verbatim body or a macro the file does not mark) is still here, and its `\\->` is not a lambda: `macro_call` runs before `lambda` (doc 139 §2.2)".to_string (),
    })
  mut edits : Vec Edit = Vec::new ()
  collect (tokens.as_slice ()) (&mut edits)
  Ok (Rewritten {
    text = applied text edits,
    renames = Vec::new (),
    dropped = Vec::new (),
  })
```

`macro_argument` finds a backslash and arrow right after a `!` glued to a name, in the
tokens or an interpolation's. `collect` deletes each other backslash and brackets the
typed parameters after it, and `typed_parameters` walks one parameter list to its `->`.

```voltaic
macro_argument : &[Token] -> Option usize
macro_argument toks =
  mut at = 2
  loop
    Some t = toks.get at else break
    | t.kind == TokenKind::Backslash && toks[at - 1].kind == TokenKind::Bang && &toks[at - 2].kind is TokenKind::Ident _ && toks[at - 2].span.1 == toks[at - 1].span.0 =
      return Some t.span.0
    at += 1
  mut it = toks.iter ()
  loop
    t = it.next ()?
    | &t.kind is TokenKind::Str { parts, .. } && interpolated_macro parts is Some found =
      return Some found
    | _                                                                                 = ()

interpolated_macro : &[StrPart] -> Option usize
interpolated_macro parts =
  mut it = parts.iter ()
  loop
    part = it.next ()?
    | part is StrPart::Interp { tokens, .. } && macro_argument (tokens.as_slice ()) is Some found =
      return Some found
    | _                                                                                           = ()

collect : &[Token] -> &mut Vec Edit -> ()
collect toks edits =
  mut at = 0
  loop
    Some t = toks.get at else break
    | &t.kind is TokenKind::Str { parts, .. } =
      mut it = parts.iter ()
      loop
        Some part = it.next () else break
        | part is StrPart::Interp { tokens, .. } = collect (tokens.as_slice ()) edits
        | _                                      = ()
    | t.kind == TokenKind::Backslash          =
      edits.push (t.span.0, t.span.1, String::new ())
      typed_parameters toks (at + 1) edits
    | _                                       = ()
    at += 1
  ()

typed_parameters : &[Token] -> usize -> &mut Vec Edit -> ()
typed_parameters toks from edits =
  mut at = from
  loop
    Some t = toks.get at else break
    | t.kind is TokenKind::Arrow or TokenKind::Newline or TokenKind::Eof                                  =
      break
    | t.kind == TokenKind::LParen                                                                         =
      at := after_group toks at
      continue
    | &t.kind is TokenKind::Ident _ && (toks.get (at + 1)).is_some_and (\n -> n.kind == TokenKind::Colon) =
      ends = type_end toks (at + 2)
      edits.push (t.span.0, t.span.0, "(".to_string ())
      edits.push (toks[ends - 1].span.1, toks[ends - 1].span.1, ")".to_string ())
      at := ends
      continue
    | _                                                                                                   = ()
    at += 1
  ()
```

`type_end` is the index after the type atom that starts at `from`, and `after_group` the
index after the bracketed group that opens at `at`.

```voltaic
type_end : &[Token] -> usize -> usize
type_end toks from =
  mut at = from
  loop
    Some t = toks.get at else return at
    | t.kind is TokenKind::Amp or TokenKind::AndAnd or TokenKind::Kw (Keyword::Mut) or TokenKind::Label _ =
      at += 1
    | _                                                                                                   =
      break
  Some t = toks.get at else return at
  | t.kind is TokenKind::LParen or TokenKind::LBracket =
    return after_group toks at
  at += 1
  loop
    | !((toks.get at).is_some_and (\n -> n.kind == TokenKind::ColonColon)) =
      break
    at += 2
  at

after_group : &[Token] -> usize -> usize
after_group toks at =
  mut depth : usize = 0
  mut i             = at
  loop
    Some t = toks.get i else return i
    | t.kind is TokenKind::LParen or TokenKind::LBracket =
      depth += 1
    | t.kind is TokenKind::RParen or TokenKind::RBracket =
      depth -= 1
      | depth == 0 =
        return i + 1
    | _                                                  = ()
    i += 1
```

`applied` makes the edits, latest first so none moves another; at one offset a deletion
goes before an insertion, so a bracket opened where a backslash stood is kept.

```voltaic
applied : &str -> Vec Edit -> String
applied text edits =
  mut sorted = edits
  sorted.sort_by_key (\edit -> std::cmp::Reverse (edit.0, edit.1))
  mut out = text.to_string ()
  mut it = sorted.into_iter ()
  loop
    Some edit = it.next () else break
    out.replace_range (edit.0..edit.1) (edit.2.as_str ())
  out
```
