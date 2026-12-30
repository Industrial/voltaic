# One function, two colours

A function whose only effect comes from a function it is passed can be called with a
synchronous argument or an asynchronous one. Rust needs two functions for that. This
pass makes them: a plain copy and an `_async` copy of each such function, with every
call site pointed at the copy its argument needs. [doc 107, Colourless Async](<../../../docs/107 - 109 - Colourless Async.md>) is the design.

A `Site` is one call found during a walk: the callee, the effect row of the call in
general and whether this call suspends. A `Plan` is the state of one walk, over either a
copy being made or an ordinary caller.

```voltaic
import voltaic_ast.Span
import voltaic_lattice.{Effect, Inferred, Row}

pub SUFFIX : &str = "_async"
```

A `Candidate` is a function with at least one parameter that carries an effect
variable. A `Copy` is one of its two copies and the copies that copy calls in turn.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Site
  pub callee   String
  pub span     Span
  pub generic  Row
  pub suspends bool
  pub copied   bool

@derive Debug PartialEq Eq
pub data Plan
  pub own          String
  pub params       (Vec String)
  pub colourless   (Vec String)
  pub generic      (Vec (String, Row))
  pub concrete     (Vec (String, Row))
  pub asynchronous bool
  pub sites        (RefCell (Vec Site))
  pub claimed      (RefCell (Vec Span))
  pub erased       (RefCell usize)

@derive Debug Clone
data Candidate
  name    String
  at      usize
  params  (Vec (usize, String))
  generic (Vec (String, Row))

@derive Debug Clone
data Copy
  name         String
  asynchronous bool
  decl         FnDecl
  needs        (Vec (String, bool))
```

`split` makes both copies of every candidate, then walks every other function to learn
which copies are called. `needed_copies` closes that set over the copies' own calls, and
`replace` puts the needed copies where the original stood. It refuses a candidate whose
`_async` name is already declared, an await that no site accounts for, and a candidate
that reaches itself.

```voltaic
pub(crate) split : &mut Program -> &[Inferred] -> Vec Unresolved
split program definitions =
  rows       = row_table definitions
  candidates = candidates_of program definitions $ rows.as_slice!
  | candidates.is_empty! = Vec.new!
  | _                    =
    names : Vec String = (candidates.iter!.map (c -> c.name.clone!)).collect!
    open = Vec.new!
    mut edges = Vec.new!
    made = Vec.new!
    it = candidates.iter!
    loop
      Some candidate = it.next! else break
      | &program.items[candidate.at] is Item.Fn f =
        | declared program $ &format "{candidate.name}{SUFFIX}" = open.push (collision f)
        each = [false, true].iter!
        loop
          Some asynchronous = each.next! else break
          copy = copy_of f candidate names.as_slice! rows.as_slice! $ *asynchronous
          open.extend (unawaited (&copy.1) $ &copy.2)
          | not *asynchronous = edges.extend (edges_of candidate names.as_slice! $ &copy.1)
          made.push copy.0
    open.extend (recursions (&candidates) $ edges.as_slice!)
    callers = Plan
      own: String.new!
      params: Vec.new!
      colourless: names.clone!
      generic: rows.clone!
      concrete: rows.clone!
      asynchronous: false
      sites: RefCell.new $ Vec.new!
      claimed: RefCell.new $ Vec.new!
      erased: RefCell.new 0
    it = program.items.iter_mut!
    loop
      Some item = it.next! else break
      | item is Item.Fn f and names.contains (&f.name.text) = ()
      | _                                                   = crate.visit.rewrite_item item (Pass.Colour $ &callers)
    sites   = callers.sites.into_inner!
    claimed = callers.claimed.into_inner!
    open.extend (unawaited sites.as_slice! $ claimed.as_slice!)
    roots  = needs_of $ sites.as_slice!
    needed = needed_copies program (&candidates) made.as_slice! $ roots.as_slice!
    replace program (&candidates) made needed
    seen : Vec Span = Vec.new!
    open.retain (u ->
      | seen.contains (&u.span) = false
      | _                       =
        seen.push u.span
        true)
    open

row_table : &[Inferred] -> Vec (String, Row)
row_table definitions = (definitions.iter!.map (d -> (d.name.clone!, d.row.clone!))).collect!

candidates_of : &Program -> &[Inferred] -> &[(String, Row)] -> Vec Candidate
candidates_of program definitions rows =
  found = Vec.new!
  it = program.items.iter!.enumerate!
  loop
    Some pair = it.next! else break
    | pair.1 is Item.Fn f =
      | f.member or f.owner.is_some! or f.sig.is_async or f.sig.ret.is_none! or f.sig.params.iter!.any (p -> p.ty.is_none!) = ()
      | definitions.iter!.find (d -> d.name == f.name.text and d.owner.is_none!) is Some definition                         =
        params = colour_parameters f definition
        | params.is_empty! = ()
        | _                =
          mut generic : Vec (String, Row) = (params.iter!.map (p -> (p.1.clone!, Row.variable $ variable_of definition p.0))).collect!
          generic.extend (rows.iter!.cloned!)
          candidate = Candidate name: f.name.text.clone! at: pair.0 params: params generic: generic
          | erasures f (&candidate) rows > 0 = found.push candidate
  found

colour_parameters : &FnDecl -> &Inferred -> Vec (usize, String)
colour_parameters f definition =
  found = Vec.new!
  it = definition.row.variables!.into_iter!
  loop
    Some v = it.next! else break
    | v.owner != f.name.text                                                                                                                                   = ()
    | f.sig.params.get v.index is Some p and p.ty.as_ref!.is_some_and (t -> voltaic_emit.voltaic_arrow (&t.text) and not voltaic_emit.curried_arrow (&t.text)) = found.push (v.index, p.name.text.clone!)
  found

variable_of : &Inferred -> usize -> voltaic_lattice.EffectVariable
variable_of definition index = 'done
  it = definition.row.variables!.into_iter!
  loop
    Some v = it.next! else break
    | v.owner == definition.name and v.index == index =
      break 'done v.clone!
  voltaic_lattice.EffectVariable.of_parameter (&definition.name) index 0

erasures : &FnDecl -> &Candidate -> &[(String, Row)] -> usize
erasures f candidate rows =
  plan    = plan_for candidate (&[]) rows false
  scratch = f.clone!
  crate.visit.rewrite_fn (&mut scratch) (Pass.Colour $ &plan)
  plan.erased.into_inner!

plan_for : &Candidate -> &[String] -> &[(String, Row)] -> bool -> Plan
plan_for candidate names rows asynchronous =
  coloured =
    | asynchronous = Row.single Effect.Suspends
    | _            = Row.empty!
  concrete : Vec (String, Row) = (candidate.params.iter!.map (p -> (p.1.clone!, coloured.clone!))).collect!
  concrete.extend (rows.iter!.cloned!)
  Plan
    own: candidate.name.clone!
    params: (candidate.params.iter!.map (p -> p.1.clone!)).collect!
    colourless: names.to_vec!
    generic: candidate.generic.clone!
    concrete: concrete
    asynchronous: asynchronous
    sites: RefCell.new $ Vec.new!
    claimed: RefCell.new $ Vec.new!
    erased: RefCell.new 0

copy_of : &FnDecl -> &Candidate -> &[String] -> &[(String, Row)] -> bool -> (Copy, Vec Site, Vec Span)
copy_of f candidate names rows asynchronous =
  plan = plan_for candidate names rows asynchronous
  decl = f.clone!
  | asynchronous =
    decl.name.text = format "{candidate.name}{SUFFIX}"
    decl.sig.is_async = true
    it = candidate.params.iter!
    loop
      Some p = it.next! else break
      | decl.sig.params.get_mut p.0 is Some param and &mut param.ty is Some ty =
        ty.text = voltaic_emit.async_param_type $ &ty.text
  crate.visit.rewrite_fn (&mut decl) (Pass.Colour $ &plan)
  sites   = plan.sites.into_inner!
  claimed = plan.claimed.into_inner!
  needs   = needs_of $ sites.as_slice!
  (Copy name: candidate.name.clone! asynchronous: asynchronous decl: decl needs: needs, sites, claimed)

needs_of : &[Site] -> Vec (String, bool)
needs_of sites = ((sites.iter!.filter (s -> s.copied)).map (s -> (s.callee.clone!, s.suspends))).collect!
```

`colour_site` is the hook for [`visit`](visit.vlt.md). At a call of a candidate or of
an effectful parameter it records a `Site` and, when the call suspends, renames the
callee to its `_async` copy. At an await inside the synchronous copy it removes the
await when the awaited effect is the copy's own variable, leaving the binding. A `~` before
the awaited call keeps its `Result` as a value (#513), and the call is found through it.

```voltaic
pub(crate) colour_site : &mut Expr -> &Plan -> ()
colour_site e plan =
  | e is Expr.Call { callee, args, span, .. } =
    | callee.as_mut! is Expr.Ident name =
      copied = plan.colourless.contains (&name.text)
      | not copied and not plan.params.contains (&name.text) = ()
      | _                                                    =
        generic  = voltaic_lattice.call_row (&name.text) args.as_slice! plan.generic.as_slice!
        concrete = voltaic_lattice.call_row (&name.text) args.as_slice! plan.concrete.as_slice!
        suspends = concrete.holds (&Effect.Suspends)
        plan.sites.borrow_mut!.push (Site
          callee: name.text.clone!
          span: *span
          generic: generic
          suspends: suspends
          copied: copied)
        | copied and suspends =
          name.text = format "{name.text}{SUFFIX}"
        ()
      ()
    | _                                 = ()
  | e is Expr.Await { pattern, value, span }  =
    at    = called_at $ bare value
    found = (plan.sites.borrow!.iter!.find (s -> Some s.span == at)).cloned!
    | &found is Some site = plan.claimed.borrow_mut!.push site.span
    generic =
      | found is Some site = site.generic
      | found is None      = voltaic_lattice.expr_row_with value plan.generic.as_slice!
    | plan.asynchronous or not owns plan (&generic) = ()
    | _                                             =
      *plan.erased.borrow_mut! += 1
      held = (**value).clone!
      *e =
        | pattern is Some bound = Expr.Binding $ Box.new (Binding
          pattern: bound.clone!
          ty: None
          value: held
          is_mut: false
          r#otherwise: None
          span: *span)
        | pattern is None       = held
      ()
  | _                                         = ()

owns : &Plan -> &Row -> bool
owns plan reached = reached.variables!.iter!.any (v -> v.owner == plan.own)

called_at : &Expr -> Option Span
called_at (Expr.Call { span, .. }) = Some $ *span
called_at _ = None

bare : &Expr -> &Expr
bare (Expr.Paren { inner, .. }) = bare inner
bare (Expr.Unary { op = UnaryOp.Reify, operand, .. }) = bare operand
bare other = other
```

The refusals, the edges between candidates that `recursions` searches, and the closure
over needed copies.

```voltaic
unawaited : &[Site] -> &[Span] -> Vec Unresolved
unawaited sites claimed =
  found = Vec.new!
  it = sites.iter!
  loop
    Some site = it.next! else break
    | not site.suspends or claimed.contains (&site.span) = ()
    | _                                                  =
      shown =
        | site.copied = format "this call reaches `{site.callee}{SUFFIX}`, the async copy of `{site.callee}`, and nothing awaits it"
        | _           = format "this call of `{site.callee}` is not awaited, and the async copy takes `{site.callee}` as an `async` function"
      help =
        | site.copied = format "the call's row is `async` once `{site.callee}`'s effect variable is instantiated, so it reaches the async copy, and Voltaic inserts no await the author did not write. Mark it with `<-`, as in `got <- {site.callee} …`, or call `{site.callee}{SUFFIX}` by name to hold the future as a value (#152)."
        | _           = "mark every call of an effect-polymorphic parameter with `<-`: the sync copy drops the mark and the async copy keeps it as `.await`, so each suspension point is written down (#152).".to_string!
      found.push (Unresolved name: help shown: shown span: site.span code: Code.UnawaitedCopy related: Vec.new!)
  found

collision : &FnDecl -> Unresolved
collision f = Unresolved
  name: format "a function written once over a callback's colour is emitted twice: the sync copy under its own name and the async copy with `{SUFFIX}` appended. Both are public API, so the second name must be free. Rename one of the two (#152)."
  shown: format "`{f.name.text}`'s async copy would be named `{f.name.text}{SUFFIX}`, which this file already declares"
  span: f.name.span
  code: Code.CopyNameCollision
  related: Vec.new!

declared : &Program -> &str -> bool
declared program name = program.items.iter!.any (item ->
  | item is Item.Fn f    = f.name.text == name
  | item is Item.Const c = c.name.text == name
  | item is Item.Data d  = d.name.text == name
  | item is Item.Type a  = a.name.text == name
  | _                    = false)

edges_of : &Candidate -> &[String] -> &[Site] -> Vec (String, String, Span)
edges_of candidate names sites =
  found = Vec.new!
  it = sites.iter!
  loop
    Some site = it.next! else break
    | names.contains (&site.callee) and site.generic.variables!.iter!.any (v -> v.owner == candidate.name) = found.push (candidate.name.clone!, site.callee.clone!, site.span)
  found

recursions : &[Candidate] -> &[(String, String, Span)] -> Vec Unresolved
recursions candidates edges =
  found = Vec.new!
  it = candidates.iter!
  loop
    Some candidate = it.next! else break
    it1 = edges.iter!
    loop
      Some edge = it1.next! else break
      | edge.0 != candidate.name or not reaches edges (&edge.1) (&candidate.name) = ()
      | _                                                                         =
        found.push (Unresolved
          name: format "a recursive `async fn` is a future that contains itself, and Rust sizes one only behind an allocation such as `Box::pin`. Voltaic inserts no allocation the author did not write, so the async copy is refused. Recurse through a loop instead, or write `{candidate.name}` `async` yourself and box the recursive call with `Box::pin` (#152)."
          shown: format "`{candidate.name}` reaches itself with its own callback, so its async copy `{candidate.name}{SUFFIX}` would be a recursive `async fn`"
          span: edge.2
          code: Code.AsyncRecursion
          related: Vec.new!)
        break
  found

reaches : &[(String, String, Span)] -> &str -> &str -> bool
reaches edges from target = 'done
  seen : Vec String = Vec.new!
  pending           = vec $ from.to_string!
  loop
    Some at = pending.pop! else break
    | at == target =
      break 'done true

    | seen.contains (&at) = ()
    | _                   =
      seen.push at.clone!
      it = edges.iter!
      loop
        Some edge = it.next! else break
        | edge.0 == at = pending.push edge.1.clone!
  false

needed_copies : &Program -> &[Candidate] -> &[Copy] -> &[(String, bool)] -> Vec (String, bool)
needed_copies program candidates made roots =
  mut needed : Vec (String, bool) = Vec.new!
  pending = roots.to_vec!
  it = candidates.iter!
  loop
    Some candidate = it.next! else break
    | &program.items[candidate.at] is Item.Fn f and f.visibility != Visibility.Private =
      pending.push (candidate.name.clone!, false)
      pending.push (candidate.name.clone!, true)
  close needed pending made
  it = candidates.iter!
  loop
    Some candidate = it.next! else break
    | not needed.iter!.any (n -> n.0 == candidate.name) = close needed (vec (candidate.name.clone!, false)) made
  needed

close : &mut Vec (String, bool) -> Vec (String, bool) -> &[Copy] -> ()
close needed pending made =
  pending = pending
  loop
    Some at = pending.pop! else break
    | needed.contains (&at) = ()
    | _                     =
      needed.push at.clone!
      | made.iter!.find (c -> c.name == at.0 and c.asynchronous == at.1) is Some copy = pending.extend (copy.needs.iter!.cloned!)

replace : &mut Program -> &[Candidate] -> Vec Copy -> Vec (String, bool) -> ()
replace program candidates made needed =
  order : Vec (usize, String) = (candidates.iter!.map (c -> (c.at, c.name.clone!))).collect!
  order.sort_by_key (b -> std.cmp.Reverse b.0)
  it = order.into_iter!
  loop
    Some entry = it.next! else break
    kept : Vec (&Copy) = (made.iter!.filter (c -> c.name == entry.1 and needed.contains (&(c.name.clone!, c.asynchronous)))).collect!
    _ = program.items.remove entry.0
    it1 = kept.into_iter!.enumerate!.rev!
    loop
      Some pair = it1.next! else break
      mut decl = pair.1.decl.clone!
      | pair.0 > 0 =
        decl.leading = Vec.new!
      program.items.insert entry.0 (Item.Fn decl)
```
