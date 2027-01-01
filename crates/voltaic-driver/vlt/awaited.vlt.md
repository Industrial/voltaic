# A `do` block over a future

When a `do` block's class is the one whose bind is `.await`, the block is an `async`
body: each drawn row awaits. This module rewrites the two places such a block appears.
[doc 103, Specialised Classes](<../../../docs/103 - 105 - Specialised Classes.md>) has the lowering and [doc 107, Colourless Async](<../../../docs/107 - 109 - Colourless Async.md>) how a function's colour is decided.

`await_tail` handles a function whose whole body ends in such a block and whose return
type is written `impl Future<Output = T>`. It splices the block's rows into the body,
marks the function `async`, and writes the return type as `T`.

```voltaic
import voltaic_ast.Span

pub LAST : &str = "__vlt_last"

pub(crate) await_tail : &mut FnDecl -> Option (&str) -> &Rewrites -> ()
await_tail f head plan = 'done
  | f.clauses.len! != 1 = ()
  | _                   =
    | f.sig.ret.clone! is Some ret =
      | (output_of $ &ret.text) is Some element =
        | &mut f.clauses[0].body is ClauseBody.Plain block =
          | block.stmts.last! is Some last =
            Expr.Do {
              body,
              span,
              ..
            } = &last.expr else break 'done ()
            | not plan.awaited_at (*span) head = ()
            | _                                =
              rows    = awaited_rows body
              leading = last.leading.clone!
              _       = block.stmts.pop!
              first   = true
              it = rows.stmts.into_iter!
              loop
                Some row = it.next! else break
                mut kept = row
                | first =
                  kept.leading = leading.clone!
                  first = false
                block.stmts.push kept
              f.sig.is_async = true
              f.sig.ret = Some (TypeExpr text: element span: ret.span)
              ()
            ()
          | _                              = ()
          ()
        | _                                                = ()
        ()
      | _                                       = ()
      ()
    | _                            = ()
    ()
```

`awaited_rows` sequences a block's rows and awaits the last one.

```voltaic
pub(crate) awaited_rows : &Block -> Block
awaited_rows body =
  mut rows = voltaic_emit.sequenced body
  | rows.stmts.pop! is Some last =
    at = last.span
    rows.stmts.push (Stmt
      expr: Expr.Await
        pattern: Some $ Pattern.Binding (Ident text: LAST.to_string! span: at)
        value: Box.new last.expr
        span: at
      span: at
      leading: last.leading
      trailing: None)
    rows.stmts.push (Stmt
      expr: Expr.Ident (Ident text: LAST.to_string! span: at)
      span: at
      leading: Vec.new!
      trailing: last.trailing)
    rows
  | _                            = rows
```

`lifted` handles a block in any other position: it becomes a call of `path` on an
`async move` block. When the last row is a `pure`, the value replaces the row and is not
awaited.

```voltaic
pub(crate) lifted : &str -> &Block -> &[(Span, Expr)] -> Span -> Expr
lifted path body pures span =
  tail = body.stmts.last!.and_then (last -> pures.iter!.find (p -> p.0 == last.span))
  rows =
    | tail is Some found =
      mut rows = voltaic_emit.sequenced body
      | rows.stmts.last_mut! is Some last =
        last.expr = found.1.clone!
      rows
    | tail is None       = awaited_rows body
  Expr.Call
    callee: Box.new $ Expr.Path text: path.to_string! span: (span.0, span.0 + 2)
    args: vec (Expr.AsyncBlock body: rows is_move: true span: span)
    is_dollar: false
    span: span
```

`infer_async` is #520's `async` inferred from the body
([doc 140 §9](<../../../docs/140 - 141 - What Is Implicit.md#9-520--async-is-inferred-from-the-effect-row>)).
A free function that awaits a call to an async function of the same file, with `<-`
outside an async block, a `do` block, a lambda or a nested item, is `async` whether or not
its signature says so, found to a fixed point so a chain of them is inferred whole; in 3.x the same function
without the marker was rustc's *"`await` is only allowed inside `async` functions"*, so
nothing that built changes. Two shapes have no await to infer from, and take `@async`, an
attribute consumed here that never reaches the `.vrs`: above a signature, a function that
must be async but awaits nothing; above a local binding, a block that is a future value,
`let work = async { … };`. The written `async` marker and `async` blocks stay legal in the
window. Only a call to a function known to be async seeds the inference, because `<-` on
a colourless call ([doc 107](<../../../docs/107 - 109 - Colourless Async.md>)) is not an
await of a future and must leave its function's colour to [`colourless`](colourless.vlt.md).
A local bound under `@async` is a future too, so awaiting it makes its function async.
A member of a class block is read the same way (`marked`): `@async` above its signature
makes it async, and so does awaiting a function the file knows is async. Awaiting a call
into a dependency, such as `tokio.task.spawn_blocking`, seeds nothing, since the compiler
cannot tell that call's future from a colourless call, so such a member takes `@async`.

```voltaic
pub(crate) infer_async : &mut Program -> ()
infer_async program =
  known : Vec String = Vec.new!
  it = program.items.iter_mut!
  loop
    Some item = it.next! else break
    | item is Item.Fn f           =
      marked f $ &mut known
      | f.sig.is_async = known.push f.name.text.clone!
    | item is Item.Instance block =
      members = block.members.iter_mut!
      loop
        Some member = members.next! else break
        | member is ClassMember.Method f = marked f $ &mut known
    | _                           = ()
  loop
    grew = false
    walk = program.items.iter_mut!
    loop
      Some item = walk.next! else break
      | item is Item.Fn f and not f.sig.is_async and f.clauses.iter!.any (c -> clause_awaits c $ known.as_slice!) =
        f.sig.is_async = true
        known.push f.name.text.clone!
        grew = true
    | not grew =
      break
  blocks = program.items.iter_mut!
  loop
    Some item = blocks.next! else break
    | item is Item.Instance block =
      members = block.members.iter_mut!
      loop
        Some member = members.next! else break
        | member is ClassMember.Method f and not f.sig.is_async and f.clauses.iter!.any (c -> clause_awaits c $ known.as_slice!) =
          f.sig.is_async = true

marked : &mut FnDecl -> &mut Vec String -> ()
marked f known =
  | consumed $ &mut f.leading =
    f.sig.is_async = true
  clauses = f.clauses.iter_mut!
  loop
    Some clause = clauses.next! else break
    | &mut clause.body is ClauseBody.Plain block = known.extend (deferred_blocks block)

consumed : &mut Vec voltaic_ast.Trivia -> bool
consumed leading =
  before = leading.len!
  leading.retain (t -> not (t.kind == voltaic_ast.TriviaKind.Attribute and t.text.trim! == "async"))
  leading.len! != before

deferred_blocks : &mut Block -> Vec String
deferred_blocks block =
  names : Vec String = Vec.new!
  it = block.stmts.iter_mut!
  loop
    Some stmt = it.next! else break
    | not consumed (&mut stmt.leading) = ()
    | &mut stmt.expr is Expr.Binding b =
      | &b.pattern is Pattern.Binding name = names.push name.text.clone!
      at   = b.value.span!
      held = std.mem.replace (&mut b.value) (Expr.Unit span: at)
      body =
        | held is Expr.Block { body, .. } = body
        | _                               = Block
          stmts: vec (Stmt expr: held span: at leading: Vec.new! trailing: None)
          span: at
      b.value = Expr.AsyncBlock body: body is_move: false span: at
  names

clause_awaits : &Clause -> &[String] -> bool
clause_awaits clause known = body_awaits (&clause.body) known

body_awaits : &ClauseBody -> &[String] -> bool
body_awaits (ClauseBody.Plain block) known  = block_awaits block known
body_awaits (ClauseBody.Guarded rows) known = rows.iter!.any (r -> block_awaits (&r.body) known)

block_awaits : &Block -> &[String] -> bool
block_awaits block known = block.stmts.iter!.any (s -> awaits (&s.expr) known)

awaits : &Expr -> &[String] -> bool
awaits e known =
  | e is Expr.Await { value, .. }                                       = awaits_future value known
  | e is Expr.AsyncBlock { .. } or Expr.Lambda { .. } or Expr.Do { .. } = false
  | e is Expr.Item { .. }                                               = false
  | e is Expr.Block { body, .. } or Expr.UnsafeBlock { body, .. }       = block_awaits body known
  | e is Expr.Loop { body, .. }                                         = block_awaits body known
  | e is Expr.For { source, body, .. }                                  = awaits source known or block_awaits body known
  | e is Expr.If { then_block, r#otherwise, .. }                        = block_awaits then_block known or r#otherwise.as_ref!.is_some_and (b -> block_awaits b known)
  | e is Expr.Ladder { rows, .. }                                       = rows.iter!.any (r -> block_awaits (&r.body) known)
  | e is Expr.Case { scrutinee, arms, .. }                              = awaits scrutinee known or arms.iter!.any (a -> awaits (&a.body) known)
  | e is Expr.Binding b                                                 = awaits (&b.value) known
  | e is Expr.Paren { inner, .. } or Expr.Try { inner, .. }             = awaits inner known
  | e is Expr.Return { value, .. }                                      = value.as_ref!.is_some_and (v -> awaits v known)
  | _                                                                   = false

awaits_future : &Expr -> &[String] -> bool
awaits_future value known =
  | value is Expr.Paren { inner, .. }                                       = awaits_future inner known
  | value is Expr.Call { callee, .. } and callee.as_ref! is Expr.Ident name = known.contains (&name.text)
  | value is Expr.Ident name                                                = known.contains (&name.text)
  | _                                                                       = false
```

`colours` says, for each function and instance member of a program `infer_async` has
marked, whether it is emitted `async fn`: it is marked `async`, or it returns a written
`impl Future<Output = T>` and its body ends in a `do` block, which `await_tail` makes an
`async fn` returning `T`. `voltaic sig` prints `async` in a row exactly when this says so
(owner's ruling of 2027-01-01, #520), because a call that is not awaited is a future and
suspends nothing, and an `async move` block is a value.

```voltaic
pub(crate) colours : &Program -> Vec (Span, bool)
colours program =
  found : Vec (Span, bool) = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f           = found.push (f.span, coloured f)
    | item is Item.Instance block =
      members = block.members.iter!
      loop
        Some member = members.next! else break
        | member is ClassMember.Method f = found.push (f.span, coloured f)
    | _                           = ()
  found

coloured : &FnDecl -> bool
coloured f = f.sig.is_async or future_tail f

future_tail : &FnDecl -> bool
future_tail f =
  written = f.sig.ret.as_ref!.is_some_and (ret -> (output_of $ &ret.text).is_some!)
  | not written or f.clauses.len! != 1           = false
  | &f.clauses[0].body is ClauseBody.Plain block =
    | block.stmts.last! is Some last and &last.expr is Expr.Do { .. } = true
    | _                                                               = false
  | _                                            = false
```

`output_of` reads `T` out of `impl Future<Output = T>`.

```voltaic
pub(crate) output_of : &str -> Option String
output_of text =
  inner = ((text.trim!.strip_prefix "impl Future<").and_then (t -> t.strip_suffix '>'))?
  pair  = inner.split_once '='
  | pair.0.trim! != "Output" = None
  | _                        = Some $ pair.1.trim!.to_string!

test "a future's output is read off its written type"
  assert_eq (output_of "impl Future<Output = (u8, char)>") (Some $ "(u8, char)".to_string!)
  assert_eq (output_of "Option<u8>") None
```
