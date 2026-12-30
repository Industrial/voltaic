# What an asynchronous block captures

A `do` block lowered to an `async move` block takes ownership of every name it mentions.
[`specialise`](specialise.vlt.md) uses the three questions answered here to find the
captures that will not compile; [doc 103, Specialised Classes](<../../../docs/103 - 105 - Specialised Classes.md>) has the lowering.

`captured_sources` lists the rows after the first whose source is a bare name that the
row before it did not bind.

```voltaic
import voltaic_ast.Span

pub(crate) captured_sources : &Block -> Vec (String, Span)
captured_sources body =
  found = Vec.new!
  previous : Vec String = Vec.new!
  at = 0
  it = body.stmts.iter!
  loop
    Some stmt = it.next! else break
    at += 1
    source =
      | &stmt.expr is Expr.Await { value, .. } = value.as_ref!
      | &stmt.expr is other                    = other
    | at > 1 and bare source is Expr.Ident id and not previous.contains (&id.text) = found.push (id.text.clone!, id.span)
    previous =
      | &stmt.expr is Expr.Await { pattern = Some p, .. } = p.binders!
      | _                                                 = Vec.new!
  found

bare : &Expr -> &Expr
bare e =
  | e is Expr.Paren { inner, .. } = bare inner
  | _                             = e
```

`borrowed_in` lists the parameters of a single-clause function that are bound by name
and typed as a borrow shorter than `'static`, each with its type.

```voltaic
pub(crate) borrowed_in : &Item -> Vec (String, String)
borrowed_in item =
  found = Vec.new!
  | item is Item.Fn f =
    | f.clauses.as_slice! is [clause] =
      it = f.sig.params.iter!.zip clause.patterns.iter!
      loop
        Some pair = it.next! else break
        | &pair.0.ty is Some written and is_short_borrow (&written.text) and pair.1 is Pattern.Binding name = found.push (name.text.clone!, written.text.clone!)
      found
    | _                               = found
  | _                 = found

is_short_borrow : &str -> bool
is_short_borrow text =
  trimmed = text.trim!
  trimmed.starts_with '&' and not trimmed.starts_with "&'static"
```

`borrowed_captures` walks a block's rows and reports each mention of such a parameter,
with the parameter's type. A row that rebinds the name ends its tracking.
`mention_site` is the hook that records the names an expression mentions.

```voltaic
pub(crate) borrowed_captures : &Block -> &[(String, String)] -> Vec (String, Span, String)
borrowed_captures body borrowed =
  live : Vec (String, String) = borrowed.to_vec!
  found = Vec.new!
  at = 0
  it = body.stmts.iter!
  loop
    Some stmt = it.next! else break
    at += 1
    | at > 1 =
      mentions = RefCell.new $ Vec.new!
      mut row  = stmt.expr.clone!
      crate.visit.rewrite_expr (&mut row) (Pass.Binders $ &mentions)
      named = RefCell.new $ Vec.new!
      crate.visit.rewrite_expr (&mut row) (Pass.Mentions $ &named)
      it1 = named.into_inner!.into_iter!
      loop
        Some use_of = it1.next! else break
        | live.iter!.find (b -> b.0 == use_of.0) is Some held and not mentions.borrow!.iter!.any (m -> m.0 == use_of.0 and m.1.0 <= use_of.1.0 and use_of.1.1 <= m.1.1) = found.push (use_of.0.clone!, use_of.1, held.1.clone!)

    | &stmt.expr is Expr.Await { pattern = Some p, .. } =
      rebound = p.binders!
      live.retain (b -> not rebound.contains (&b.0))
  found

pub(crate) mention_site : &mut Expr -> &RefCell (Vec (String, Span)) -> ()
mention_site e names =
  | e is Expr.Ident id = names.borrow_mut!.push (id.text.clone!, id.span)
```

## Closures that must own their captures

`moving_closures` is #519's inference
([doc 141 §8](<../../../docs/140 - 141 - What Is Implicit.md#8-519--move-is-inferred>)): the
spans of the closures written without `move` that the emitter writes `move`. A closure is
`move` when it escapes the frame that owns a capture and some capture would otherwise be
taken by reference, or when a capture inside it is written `x@owned`. It escapes when it is
part of a function's result and the written result type is an `impl` or a `Box`, or when it
is passed to `std::thread::spawn` or to a parameter of this file whose written type is
`'static` or a `Box`. Anything else, such as a closure handed to a callee Voltaic cannot
see, gets no `move`, and rustc's `E0373` names the capture.

```voltaic
pub(crate) moving_closures : &Program -> &voltaic_lattice.Query -> Vec Span
moving_closures program query =
  escaping : Vec Span = ((escaping_closures program).iter!.map (c -> c.span!)).collect!
  found = Vec.new!
  it = (crate.borrow.closures_of program).into_iter!
  loop
    Some closure = it.next! else break
    | not found.contains (&closure.span!) and needs_move (&closure) (escaping.contains (&closure.span!)) query = found.push closure.span!
  found
```

`escaping_closures` lists the closures that escape: those in the last line of a clause of a
function whose result type is an `impl` or a `Box`, and those passed to a call that keeps
them (`keeps`). `closures_in` lists the closures an expression's value is built from,
through calls, method chains and brackets, without entering a closure's body; a closure
anywhere deeper in the expression is in some other call's argument, which that call
answers for.

```voltaic
escaping_closures : &Program -> Vec Expr
escaping_closures program =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f and &f.sig.ret is Some ret =
      shown = ret.text.trim!
      | not (shown.starts_with "impl " or shown.starts_with "Box") = ()
      | _                                                          =
        each = f.clauses.iter!
        loop
          Some clause = each.next! else break
          | &clause.body is ClauseBody.Plain block and block.stmts.last! is Some last = found.extend (closures_in $ &last.expr)
  copy  = program.clone!
  calls = RefCell.new $ Vec.new!
  crate.visit.rewrite_program (&mut copy) (Pass.Calls $ &calls)
  every = calls.into_inner!.into_iter!
  loop
    Some call = every.next! else break
    | &call is Expr.Call { callee, args, .. } =
      mut at = 0
      loop
        | at >= args.len!         =
          break
        | keeps program callee at = found.extend (closures_in $ &args[at])
        at += 1
  found

closures_in : &Expr -> Vec Expr
closures_in e =
  found = Vec.new!
  | e is Expr.Lambda { .. }                                                                                                  = found.push e.clone!
  | e is Expr.Paren { inner, .. } or Expr.Ascribe { inner, .. } or Expr.Cast { inner, .. } or Expr.ModeAscribe { inner, .. } = found.extend (closures_in inner)
  | e is Expr.Call { callee, args, .. }                                                                                      =
    found.extend (closures_in callee)
    it = args.iter!
    loop
      Some a = it.next! else break
      found.extend (closures_in a)
  | e is Expr.Dot { recv, args, .. }                                                                                         =
    found.extend (closures_in recv)
    it = args.iter!
    loop
      Some a = it.next! else break
      found.extend (closures_in a)
  | _                                                                                                                        = ()
  found
```

`keeps` is a call that keeps its argument at a position past the frame: `std::thread::spawn`
by its path, or a function of this file whose written parameter type there is `'static`
or a `Box`. `kept_type` reads that parameter's written type.

```voltaic
keeps : &Program -> &Expr -> usize -> bool
keeps program callee at = 'done
  name =
    | callee is Expr.Ident id          = id.text.clone!
    | callee is Expr.Path { text, .. } = text.clone!
    | _                                =
      break 'done false
  | name == "std::thread::spawn" or name == "thread::spawn" = true
  | _                                                       =
    | kept_type program (&name) at is Some written = written.contains "'static" or written.trim!.starts_with "Box"
    | _                                            = false

kept_type : &Program -> &str -> usize -> Option String
kept_type program name at = 'done
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f and f.owner.is_none! and f.name.text == name =
      param   = f.sig.params.get at
      written = param.ty.as_ref!?
      break 'done Some $ written.text.clone!
  None
```

`needs_move` decides one closure. It is not `move` already. A capture written `x@owned` in
its body makes it `move`. Otherwise, when it escapes, some capture must be one it would take
by reference: a capture whose type is `Copy` (a number, `bool`, `char` or a shared reference),
or one its body only reads, mutates or lends, by the demands
[`demands_in`](../../voltaic-lattice/vlt/infer_mode.vlt.md) reads from it. A capture the body
consumes is already taken by value, so a closure whose every capture is consumed gets no
`move`. A capture is a name the closure's body uses whose binder is a local of the
enclosing function outside the closure, by `binder_at`.

```voltaic
needs_move : &Expr -> bool -> &voltaic_lattice.Query -> bool
needs_move closure escapes query = 'done
  Expr::Lambda {
    body,
    is_move,
    span,
    ..
  } = closure else break 'done false
  | *is_move = false
  | _        =
    demands = voltaic_lattice.demands_in body
    | owned_capture body (*span) query = true
    | not escapes                      = false
    | _                                =
      it = demands.iter!
      loop
        Some demand = it.next! else break
        | binder_at (&demand.name) demand.span.0 (*span) query is Some binder and (demand.mode != voltaic_lattice.Mode.Owned or copied (&binder) query) =
          break 'done true
      false

owned_capture : &Expr -> Span -> &voltaic_lattice.Query -> bool
owned_capture body at query = (crate.borrow.owned_in body).iter!.any (held -> (binder_at (&held.0) held.1.0 at query).is_some!)
```

`binder_at` is the binder a name used at an offset inside a closure reaches, when it is a
local of the enclosing function bound outside the closure: the innermost binder of that
name whose scope reaches the use, as the query layer resolves a reference, and not a
definition. `copied` is a capture whose binder Lattice typed as a number, `bool`, `char` or
a shared reference, which a closure takes by reference however its body uses it.

```voltaic
pub(crate) binder_at : &str -> usize -> Span -> &voltaic_lattice.Query -> Option voltaic_lattice.Local
binder_at name offset closure query =
  found = (query.report.store.locals!.iter!.filter (l -> l.name == name and l.is_binder! and l.reaches offset)).min_by_key (l -> (l.visible.1 - l.visible.0, usize.MAX - l.span.0))
  local = found?
  | local.site == voltaic_lattice.Site.Defined or closure.0 <= local.span.0 and local.span.0 < closure.1 = None
  | _                                                                                                    = Some $ local.clone!

copied : &voltaic_lattice.Local -> &voltaic_lattice.Query -> bool
copied binder query = 'done
  | query.type_at binder.span.0 is Some typing =
    voltaic_lattice::Ty::Con {
      name,
      ..
    } = typing.ty else break 'done false
    name == "&" or name == "bool" or name == "char" or crate.borrow.PRIMITIVES.contains (&name.as_str!) and name != "str"
  | _                                          = false
```

`written_moves` is what the `move` rewrite ([`migrate4/moving`](migrate4/moving.vlt.md))
may delete: the spans of the closures written `move` that `moving_closures` would make
`move` if the keyword were not there. `unmoved` is a closure with its `move` taken off, and
`written_move` a closure that carries one.

```voltaic
pub(crate) written_moves : &Program -> &voltaic_lattice.Query -> Vec Span
written_moves program query =
  escaping : Vec Span = ((escaping_closures program).iter!.map (c -> c.span!)).collect!
  found = Vec.new!
  it = (crate.borrow.closures_of program).into_iter!
  loop
    Some closure = it.next! else break
    | written_move (&closure) and needs_move (&(unmoved $ &closure)) (escaping.contains (&closure.span!)) query = found.push closure.span!
  found

written_move : &Expr -> bool
written_move (Expr.Lambda { is_move, .. }) = *is_move
written_move _ = false

unmoved : &Expr -> Expr
unmoved closure =
  bare = closure.clone!
  | &mut bare is Expr.Lambda { is_move, .. } =
    *is_move = false
  bare
```
