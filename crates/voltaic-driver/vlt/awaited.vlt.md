# A `do` block over a future

When a `do` block's class is the one whose bind is `.await`, the block is an `async`
body: each drawn row awaits. This module rewrites the two places such a block appears.
[doc 103, Specialised Classes](<../../../docs/103 - 105 - Specialised Classes.md>) has the lowering and [doc 107, Colourless Async](<../../../docs/107 - 109 - Colourless Async.md>) how a function's colour is decided.

`await_tail` handles a function whose whole body ends in such a block and whose return
type is written `impl Future<Output = T>`. It splices the block's rows into the body,
marks the function `async`, and writes the return type as `T`.

```voltaic
@!voltaic::propagate

import voltaic_ast::Span

pub const LAST : &str = "__vlt_last"

pub(crate) await_tail : &mut FnDecl -> Option (&str) -> &Rewrites -> ()
await_tail f head plan =
  | f.clauses.len () != 1 =
    return ()
  Some ret = f.sig.ret.clone () else return ()
  Some element = output_of $ &ret.text else return ()
  ClauseBody::Plain block = &mut f.clauses[0].body else return ()
  Some last = block.stmts.last () else return ()
  Expr::Do {
    body,
    span,
    ..
  } = &last.expr else return ()
  | !plan.awaited_at (*span) head =
    return ()
  rows      = awaited_rows body
  leading   = last.leading.clone ()
  _         = block.stmts.pop ()
  mut first = true
  mut it = rows.stmts.into_iter ()
  loop
    Some row = it.next () else break
    mut kept = row
    | first =
      kept.leading := leading.clone ()
      first := false
    block.stmts.push kept
  f.sig.is_async := true
  f.sig.ret := Some (TypeExpr {
    text = element,
    span = ret.span,
  })
  ()
```

`awaited_rows` sequences a block's rows and awaits the last one.

```voltaic
pub(crate) awaited_rows : &Block -> Block
awaited_rows body =
  mut rows = voltaic_emit::sequenced body
  Some last = rows.stmts.pop () else return rows
  at = last.span
  rows.stmts.push (Stmt {
    expr = Expr::Await {
      pattern = Some $ Pattern::Binding (Ident {
        text = LAST.to_string (),
        span = at,
      }),
      value = Box::new last.expr,
      span = at,
    },
    span = at,
    leading = last.leading,
    trailing = None,
  })
  rows.stmts.push (Stmt {
    expr = Expr::Ident (Ident {
      text = LAST.to_string (),
      span = at,
    }),
    span = at,
    leading = Vec::new (),
    trailing = last.trailing,
  })
  rows
```

`lifted` handles a block in any other position: it becomes a call of `path` on an
`async move` block. When the last row is a `pure`, the value replaces the row and is not
awaited.

```voltaic
pub(crate) lifted : &str -> &Block -> &[(Span, Expr)] -> Span -> Expr
lifted path body pures span =
  tail = body.stmts.last ().and_then (\last -> pures.iter ().find (\p -> p.0 == last.span))
  rows =
    | tail is Some found =
      mut rows = voltaic_emit::sequenced body
      | rows.stmts.last_mut () is Some last =
        last.expr := found.1.clone ()
      rows
    | tail is None       = awaited_rows body
  Expr::Call {
    callee = Box::new $ Expr::Path {
      text = path.to_string (),
      span = (span.0, span.0 + 2),
    },
    args = vec! \-> Expr::AsyncBlock {
      body = rows,
      is_move = true,
      span,
    },
    is_dollar = false,
    span,
  }
```

`output_of` reads `T` out of `impl Future<Output = T>`.

```voltaic
pub(crate) output_of : &str -> Option String
output_of text =
  inner = ((text.trim ().strip_prefix "impl Future<").and_then (\t -> t.strip_suffix '>'))?
  pair  = inner.split_once '='
  | pair.0.trim () != "Output" =
    return None
  Some $ pair.1.trim ().to_string ()

test "a future's output is read off its written type"
  assert_eq! \-> output_of "impl Future<Output = (u8, char)>" \-> Some $ "(u8, char)".to_string ()
  assert_eq! \-> output_of "Option<u8>" \-> None
```
