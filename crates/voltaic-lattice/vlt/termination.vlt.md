# Termination

A function that cannot be shown to end has `diverge` in its row. This page finds the
evidence: a recursive call that passes no smaller part of any one parameter, recursion
through more than one function, and a loop with no proof that it ends. Each is a `Witness`,
and a function with none is total
([doc 106 §2](<../../../docs/106 - 108 - Total Functions.md#2-structural-recursion-on-one-argument>),
[§3](<../../../docs/106 - 108 - Total Functions.md#3-loops>)).

```voltaic
import voltaic_ast.{Block, ClassMember, ClauseBody, Condition, ConditionOperand, Expr, FnDecl, Item, Pattern, Program, Qualifier, Span, StrInterpPart, UnaryOp}
```

`VIEWS` are the methods that return a view of their receiver, so a part of a parameter seen
through one is still a part of it. `ENDLESS_SOURCES` are the iterator constructors that can
run forever.

```voltaic
pub VIEWS : &[&str] = &["as_ref", "as_deref", "as_mut", "as_slice", "as_str", "borrow", "clone", "deref", "into_iter", "iter", "iter_mut", "to_owned", "to_vec"]
pub ENDLESS_SOURCES : &[&str] = &["cycle", "from_fn", "repeat", "repeat_with", "successors"]
```

`Cause` is why a call or a loop is a witness, and a `Witness` is one, with the function and
span it is in. `is_recursion` separates recursion from loops, and `explained` is the
sentence the diagnostic prints.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Cause
  = Unstructured
  | Unshrunk usize
  | Mutual String
  | Endless

@derive Debug Clone PartialEq Eq
pub data Witness
  pub function String
  pub span     Span
  pub cause    Cause

  pub is_recursion : bool
  is_recursion = cause != Cause.Endless

  pub explained : &str -> String
  explained shown =
    | &cause is Cause.Unstructured = format "the recursive call `{shown}` passes no argument that is a part of the parameter in its place, so it is not structural recursion"
    | &cause is Cause.Unshrunk at  = format "the recursive call `{shown}` does not pass a part of parameter {at + 1}, which the other recursive calls shrink, so no one argument decreases on every call"
    | &cause is Cause.Mutual other = format "the call `{shown}` reaches `{other}`, which calls back into `{it.function}`; recursion through more than one function is not checked for structure"
    | &cause is Cause.Endless      = format "`{shown}` starts a loop, and a loop with no proof that it ends counts as diverging"
```

`Walk` is the state of the walk over one function: its name and owner, whether it is a
member, the parameter offset of an implicit receiver, which locals are parts of which
parameter, the recursive calls with the parameters each one shrinks, the method calls of
its own name whose receiver may be of another type, the other calls by name, the method
calls, and the loops.

```voltaic
@derive Debug Clone Default
data Walk
  name      String
  member    bool
  owner     String
  offset    usize
  sizes     (Vec (String, usize, bool))
  locals    (Vec String)
  recursive (Vec (Span, Vec usize))
  sent_self (Vec (Span, Vec usize))
  calls     (Vec (String, Span))
  sent      (Vec (String, Span))
  loops     (Vec Span)
```

`witnesses` walks every function, builds the call graph from the walks, and reports for each
function its unstructured recursive calls, every call into a function that calls back, and
every loop. `witnesses_with` does the same knowing the type of each method call's receiver
by the call's span, and `witnesses` knows none. A method call reaches only members, and,
when its receiver's type is known, only members of that type: `(…).starts_with s` on a
`&str` inside `Cursor.starts_with` is not recursion, and `.map` on an `Option` does not call
the file's own `map` ([#737](https://github.com/Industrial/voltaic/issues/737)). `recurses`
asks whether a function has a recursion witness, and `unbounded` whether a `for` loop's
source is an endless iterator.

```voltaic
pub witnesses : &Program -> Vec Witness
witnesses program = witnesses_with program $ &[]

pub witnesses_with : &Program -> &[(Span, String)] -> Vec Witness
witnesses_with program receivers =
  functions = functions_of program
  mut walks = Vec.new!
  it = functions.iter!
  loop
    Some held = it.next! else break
    mut walk = walked held.0 held.1 $ &held.2
    settled (&mut walk) receivers
    walks.push walk
  edges = edges_of walks.as_slice! receivers
  found = Vec.new!
  it1 = walks.iter!.enumerate!
  loop
    Some pair = it1.next! else break
    walk = pair.1
    structural walk $ found
    back = reaching edges.as_slice! pair.0
    it2 = (calls_of walk).into_iter!
    loop
      Some call = it2.next! else break
      reached = targets walks.as_slice! (&call.0) call.2 $ receiver_at receivers call.1
      | reached.iter!.any (t -> *t != pair.0 and back.contains t) = found.push (Witness function: walk.name.clone! span: call.1 cause: (Cause.Mutual $ call.0.clone!))
    it3 = walk.loops.iter!
    loop
      Some at = it3.next! else break
      found.push (Witness function: walk.name.clone! span: (*at) cause: Cause.Endless)
  found

pub recurses : &[Witness] -> &str -> bool
recurses found name = found.iter!.any (w -> w.function == name and w.is_recursion!)

pub unbounded : &Expr -> bool
unbounded source =
  | source is Expr.Dot { recv, name, .. }                                           =
    | ENDLESS_SOURCES.contains (&name.text.as_str!) = true
    | _                                             = unbounded recv
  | source is Expr.Call { callee, .. } and callee.as_ref! is Expr.Path { text, .. } = ENDLESS_SOURCES.contains (&last_segment text)
  | source is Expr.Call { callee, .. } and callee.as_ref! is Expr.Ident name        = ENDLESS_SOURCES.contains (&name.text.as_str!)
  | source is Expr.Paren { inner, .. }                                              = unbounded inner
  | _                                                                               = false
```

`functions_of` lists every function of the file, with whether it is a member and the type it
is a member of, empty for a class's own members, which any type may run. `walked` walks
one: it binds the receiver and each clause's patterns to their parameter positions, then
visits the `where` bindings and the body. `explicit_receiver` says whether a clause names its
receiver.

```voltaic
functions_of : &Program -> Vec (&FnDecl, bool, String)
functions_of program =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f           = found.push (f, f.owner.is_some! or f.member, f.owner.as_ref!.map_or String.new! (o -> o.text.clone!))
    | item is Item.Instance block =
      it1 = block.members.iter!
      loop
        Some member = it1.next! else break
        | member is ClassMember.Method f = found.push (f, true, block.target.head.text.clone!)
    | item is Item.Class block    =
      it1 = block.members.iter!
      loop
        Some member = it1.next! else break
        | member is ClassMember.Method f = found.push (f, true, String.new!)
    | _                           = ()
  found

walked : &FnDecl -> bool -> &str -> Walk
walked f member owner =
  implicit = member and not f.clauses.iter!.any (c -> c.patterns.first!.is_some_and explicit_receiver)
  mut walk = Walk
    name: f.name.text.clone!
    member: member
    owner: owner.to_string!
    offset: usize.from implicit
    ...Walk.default!
  it = f.clauses.iter!
  loop
    Some clause = it.next! else break
    walk.sizes.clear!
    walk.locals.clear!
    | walk.offset == 1 =
      bind walk "it" 0 false
      bind walk "self" 0 false
    it1 = clause.patterns.iter!.enumerate!
    loop
      Some pair = it1.next! else break
      bind_pattern pair.1 (Some (pair.0 + walk.offset, false)) $ walk
    it2 = clause.wheres.iter!
    loop
      Some stmt = it2.next! else break
      visit (&stmt.expr) $ walk
    | &clause.body is ClauseBody.Plain block  = visit_block block $ walk
    | &clause.body is ClauseBody.Guarded rows =
      it3 = rows.iter!
      loop
        Some row = it3.next! else break
        | row.condition.as_ref! is Some condition = visit_condition condition $ walk
        visit_block (&row.body) $ walk
  walk

explicit_receiver : &Pattern -> bool
explicit_receiver (Pattern.Receiver { .. }) = true
explicit_receiver (Pattern.Binding name) = name.text == "it" or name.text == "self"
explicit_receiver _ = false
```

`settled` decides each method call of a member's own name: it is a recursive call unless the
receiver's type is known and is not the member's, in which case it is a method call of that
other type. `owns` says whether a member may run on a receiver of a type, which holds when
the type is unknown, is the member's, or is a pointer that derefs to it (`WRAPPERS`), and
always for a class's own members. `receiver_at` looks a call's receiver type up by its span.
`evident` is the type a receiver shows in its syntax when Lattice has not solved it: a
literal's, or the type of the fallback `unwrap_or` is given, which is the type
`Option.unwrap_or` and `Result.unwrap_or` return. `visit` reads it before deferring a call
to `settled`, so `((…).unwrap_or "").starts_with s` is a call of `str`'s method.

```voltaic
WRAPPERS : &[&str] = &["Box", "Rc", "Arc"]

settled : &mut Walk -> &[(Span, String)] -> ()
settled walk receivers =
  pending = walk.sent_self.clone!
  it = pending.iter!
  loop
    Some call = it.next! else break
    | owns walk $ receiver_at receivers call.0 = walk.recursive.push call.clone!
    | _                                        = walk.sent.push (walk.name.clone!, call.0)

owns : &Walk -> Option (&str) -> bool
owns walk (Some held) = walk.owner.is_empty! or walk.owner == held or WRAPPERS.contains (&held)
owns _ _ = true

receiver_at : &[(Span, String)] -> Span -> Option (&str)
receiver_at receivers at = (receivers.iter!.find (r -> r.0 == at)).map (r -> r.1.as_str!)

evident : &Expr -> Option String
evident e =
  | e is Expr.Paren { inner, .. }                                                    = evident inner
  | e is Expr.StrLit { .. }                                                          = Some $ "str".to_string!
  | e is Expr.StrInterp { .. }                                                       = Some $ "String".to_string!
  | e is Expr.Bool { .. }                                                            = Some $ "bool".to_string!
  | e is Expr.Char { .. }                                                            = Some $ "char".to_string!
  | e is Expr.Dot { name, args, .. } and name.text == "unwrap_or" and args.len! == 1 = evident $ &args[0]
  | _                                                                                = None
```

`structural` takes the parameter that the most recursive calls shrink. When every call
shrinks it the recursion is structural; otherwise each call that does not is a witness.
`calls_of` lists a walk's calls, each with whether it is a method call, and `targets` the
functions one can reach: a call by name reaches every function of that name, and a method
call only the members of that name that `owns` admits. `edges_of` builds the call graph
among the file's functions, by position so that a free function and a member of one name
stay apart, and `reaching` lists every function that can reach a target.

```voltaic
structural : &Walk -> &mut Vec Witness -> ()
structural walk found =
  | walk.recursive.is_empty! = ()
  | _                        =
    arity = walk.recursive.iter!.fold 0 (most call -> most.max (call.1.iter!.max!.map_or 0 (m -> m + 1)))
    best  = None
    count = 0
    at    = 0
    loop
      | not (at < arity) =
        break
      shrinking = (walk.recursive.iter!.filter (call -> call.1.contains (&at))).count!
      | shrinking > count =
        best  = Some at
        count = shrinking
      at += 1
    | count == walk.recursive.len! = ()
    | _                            =
      it = walk.recursive.iter!
      loop
        Some call = it.next! else break
        | best is Some held and call.1.contains (&held) = ()
        | _                                             =
          cause =
            | best is Some held = Cause.Unshrunk held
            | _                 = Cause.Unstructured
          found.push (Witness function: walk.name.clone! span: call.0 cause: cause)
      ()
    ()

calls_of : &Walk -> Vec (String, Span, bool)
calls_of walk =
  found : Vec (String, Span, bool) = (walk.calls.iter!.map (c -> (c.0.clone!, c.1, false))).collect!
  found.extend (walk.sent.iter!.map (c -> (c.0.clone!, c.1, true)))
  found

targets : &[Walk] -> &str -> bool -> Option (&str) -> Vec usize
targets walks name method receiver =
  found = Vec.new!
  it = walks.iter!.enumerate!
  loop
    Some pair = it.next! else break
    | pair.1.name == name and (not method or pair.1.member and owns pair.1 receiver) = found.push pair.0
  found

edges_of : &[Walk] -> &[(Span, String)] -> Vec (Vec usize)
edges_of walks receivers =
  found = Vec.new!
  it = walks.iter!
  loop
    Some walk = it.next! else break
    mut callees = Vec.new!
    it1 = (calls_of walk).into_iter!
    loop
      Some call = it1.next! else break
      it2 = (targets walks (&call.0) call.2 $ receiver_at receivers call.1).into_iter!
      loop
        Some at = it2.next! else break
        | not callees.contains (&at) = callees.push at
    found.push callees
  found

reaching : &[Vec usize] -> usize -> Vec usize
reaching edges target =
  found   = vec $ target
  changed = true
  loop
    | not changed =
      break
    changed = false
    it = edges.iter!.enumerate!
    loop
      Some edge = it.next! else break
      | not found.contains (&edge.0) and edge.1.iter!.any (callee -> found.contains callee) =
        found.push edge.0
        changed = true
  found
```

`visit` walks an expression, with `visit_block`, `visit_condition` and `visit_all` for the
containers. It records each call of the function itself as a recursive call, through a
plain name for a free function and through a path or a method call for a member, a method
call of a member's own name for `settled` to decide, every other method call as one, and
every other call by name. A lambda, a draw and a binding introduce locals; a `for` over an endless
source and a `loop` are recorded as loops, and a `for` binder is a part of its source.

```voltaic
visit_block : &Block -> &mut Walk -> ()
visit_block block walk =
  it = block.stmts.iter!
  loop
    Some stmt = it.next! else break
    visit (&stmt.expr) walk

visit_condition : &Condition -> &mut Walk -> ()
visit_condition condition walk =
  it = condition.operands.iter!
  loop
    Some operand = it.next! else break
    | operand is ConditionOperand.Expr held                       = visit held walk
    | operand is ConditionOperand.Pattern { pattern, source, .. } =
      visit source walk
      from = origin source walk
      bind_pattern pattern from walk

visit_all : &[Expr] -> &mut Walk -> ()
visit_all items walk =
  it = items.iter!
  loop
    Some item = it.next! else break
    visit item walk

visit : &Expr -> &mut Walk -> ()
visit e walk =
  | e is Expr.Call { callee, args, span, .. }                                                        =
    visit_all args.as_slice! walk
    | callee.as_ref! is Expr.Ident name and not walk.locals.contains (&name.text) =
      | name.text == walk.name and not walk.member =
        recursive_call walk (*span) walk.offset $ args.iter!.collect!
        ()
      | _                                          =
        walk.calls.push (name.text.clone!, *span)
        ()
    | _                                                                           =
      | callee.as_ref! is Expr.Path { text, .. } =
        named = last_segment text
        | foreign walk text = ()
        | _                 =
          | named == walk.name.as_str! and walk.member =
            recursive_call walk (*span) walk.offset $ args.iter!.collect!
            ()
          | _                                          =
            walk.calls.push (named.to_string!, *span)
            ()
          ()
      | _                                        =
        visit callee walk
        ()
      ()
  | e is Expr.Dot { recv, name, args, span, .. }                                                     =
    visit recv walk
    visit_all args.as_slice! walk
    | name.text == walk.name and walk.member and owns walk (evident recv).as_deref! =
      actual = vec $ recv.as_ref!
      actual.extend args.iter!
      recursive_call walk (*span) 0 actual
      | walk.recursive.pop! is Some held =
        walk.sent_self.push held
        ()
      | _                                = ()
    | _                                                                             =
      walk.sent.push (name.text.clone!, *span)
      ()
  | e is Expr.Ident name                                                                             =
    | walk.locals.contains (&name.text) = ()
    | _                                 =
      | name.text == walk.name and not walk.member =
        walk.recursive.push (name.span, Vec.new!)
        ()
      | _                                          =
        walk.calls.push (name.text.clone!, name.span)
        ()
      ()
  | e is Expr.MethodRef { name, span, .. }                                                           =
    | name.text == walk.name and walk.member =
      walk.recursive.push (*span, Vec.new!)
      ()
    | _                                      =
      walk.sent.push (name.text.clone!, *span)
      ()
  | e is Expr.UserBinary { target, lhs, rhs, span, .. }                                              =
    visit lhs walk
    visit rhs walk
    walk.calls.push (target.clone!, *span)
  | e is Expr.Field { recv, .. }                                                                     = visit recv walk
  | e is Expr.Index { recv, index, .. }                                                              =
    visit recv walk
    visit index walk
  | e is Expr.Binary { lhs, rhs, .. }                                                                =
    visit lhs walk
    visit rhs walk
  | e is Expr.Over { function, place, .. }                                                           =
    visit function walk
    visit place walk
  | e is Expr.Unary { operand, .. }                                                                  = visit operand walk
  | e is Expr.Paren { inner, .. } or Expr.Is { inner, .. } or Expr.Try { inner, .. }                 = visit inner walk
  | e is Expr.Ascribe { inner, .. } or Expr.Cast { inner, .. } or Expr.ModeAscribe { inner, .. }     = visit inner walk
  | e is Expr.Lambda { params, body, .. }                                                            =
    it = params.iter!
    loop
      Some p = it.next! else break
      forget walk $ &p.name.text
      walk.locals.push p.name.text.clone!
    visit body walk
  | e is Expr.AsyncBlock { body, .. } or Expr.UnsafeBlock { body, .. } or Expr.TryBlock { body, .. } = visit_block body walk
  | e is Expr.BindBlock { body, .. } or Expr.Do { body, .. } or Expr.Block { body, .. }              = visit_block body walk
  | e is Expr.StrInterp { parts, .. }                                                                =
    it = parts.iter!
    loop
      Some part = it.next! else break
      | part is StrInterpPart.Interp { expr, .. } = visit expr walk
  | e is Expr.Tuple { items, .. } or Expr.List { items, .. }                                         = visit_all items.as_slice! walk
  | e is Expr.MacroCall { args, .. }                                                                 = visit_all args.as_slice! walk
  | e is Expr.ArrayRepeat { value, count, .. }                                                       =
    visit value walk
    visit count walk
  | e is Expr.BinaryBuild { fields, tail, .. }                                                       =
    it = fields.iter!
    loop
      Some field = it.next! else break
      visit (&field.value) walk
    | tail is Some rest = visit rest walk
  | e is Expr.Record { head, fields, base, .. }                                                      =
    visit head walk
    it = fields.iter!
    loop
      Some field = it.next! else break
      | field.value.as_ref! is Some held = visit held walk
    | base is Some spread = visit spread walk
  | e is Expr.Comprehension { element, qualifiers, .. }                                              =
    it = qualifiers.iter!
    loop
      Some qualifier = it.next! else break
      | qualifier is Qualifier.Draw { pattern, source } =
        visit source walk
        drawn = pattern.binders!.into_iter!
        loop
          Some name = drawn.next! else break
          forget walk $ &name
          walk.locals.push name
      | qualifier is Qualifier.Guard held               = visit held walk
    visit element walk
  | e is Expr.If { condition, then_block, r#otherwise, .. }                                          =
    visit_condition condition walk
    visit_block then_block walk
    | (*r#otherwise).as_ref! is Some other = visit_block other walk
  | e is Expr.Case { scrutinee, arms, .. }                                                           =
    visit scrutinee walk
    from = origin scrutinee walk
    it = arms.iter!
    loop
      Some arm = it.next! else break
      bind_pattern (&arm.pattern) from walk
      | arm.r#guard.as_ref! is Some held = visit_condition held walk
      visit (&arm.body) walk
  | e is Expr.Ladder { rows, .. }                                                                    =
    it = rows.iter!
    loop
      Some row = it.next! else break
      | row.condition.as_ref! is Some held = visit_condition held walk
      visit_block (&row.body) walk
  | e is Expr.Binding held                                                                           =
    visit (&held.value) walk
    | held.r#otherwise.as_ref! is Some other = visit_block other walk
    from = origin (&held.value) walk
    bind_pattern (&held.pattern) from walk
  | e is Expr.Assign { target, value, .. }                                                           =
    visit target walk
    visit value walk
    | target.as_ref! is Expr.Ident name = forget walk $ &name.text
  | e is Expr.Return { value, .. } or Expr.Break { value, .. }                                       =
    | (*value).as_ref! is Some held = visit held walk
  | e is Expr.Await { value, .. } or Expr.Draw { value, .. } or Expr.Quantity { value, .. }          = visit value walk
  | e is Expr.For { binder, source, body, span, .. }                                                 =
    visit source walk
    | unbounded source = walk.loops.push (*span)
    from = (origin source walk).map (o -> (o.0, true))
    forget walk $ &binder.text
    walk.locals.push binder.text.clone!
    | from is Some o = walk.sizes.push (binder.text.clone!, o.0, o.1)
    visit_block body walk
  | e is Expr.Loop { body, span, .. }                                                                =
    walk.loops.push (*span)
    visit_block body walk
  | e is Expr.Item { item, .. }                                                                      =
    | item.as_ref! is Item.Fn inner =
      walk.locals.push inner.name.text.clone!
      it = inner.clauses.iter!
      loop
        Some clause = it.next! else break
        it1 = clause.patterns.iter!
        loop
          Some pattern = it1.next! else break
          bind_pattern pattern None walk
        | &clause.body is ClauseBody.Plain block  = visit_block block walk
        | &clause.body is ClauseBody.Guarded rows =
          it2 = rows.iter!
          loop
            Some row = it2.next! else break
            | row.condition.as_ref! is Some condition = visit_condition condition walk
            visit_block (&row.body) walk
  | _                                                                                                = ()
```

`recursive_call` records which argument positions receive a part of the parameter in the
same position. `origin` traces an expression back to a parameter through parentheses,
references, views and fields, where a field marks it as a part, and `size_of` looks a local
up. `bind_pattern`, `bound`, `bind` and `forget` keep that record as patterns bind names
and assignments rebind them. `foreign` says whether a path names another type's function,
and `last_segment` takes the final segment of a path.

```voltaic
recursive_call : &mut Walk -> Span -> usize -> Vec (&Expr) -> ()
recursive_call walk span offset actual =
  mut shrinking = Vec.new!
  it = actual.iter!.enumerate!
  loop
    Some pair = it.next! else break
    at = pair.0 + offset
    | origin pair.1 walk is Some (held, true) and held == at = shrinking.push at
  walk.recursive.push (span, shrinking)

origin : &Expr -> &Walk -> Option (usize, bool)
origin e walk =
  | e is Expr.Paren { inner, .. } or Expr.Ascribe { inner, .. } or Expr.Cast { inner, .. } or Expr.ModeAscribe { inner, .. } = origin inner walk
  | e is Expr.Unary { op, operand, .. } and (*op == UnaryOp.Deref or *op == UnaryOp.Ref or *op == UnaryOp.RefMut)            = origin operand walk
  | e is Expr.Dot { recv, name, args, .. } and args.is_empty! and VIEWS.contains (&name.text.as_str!)                        = origin recv walk
  | e is Expr.Field { recv, .. }                                                                                             = (origin recv walk).map (o -> (o.0, true))
  | e is Expr.Ident name                                                                                                     = ~size_of walk $ &name.text
  | _                                                                                                                        = None

size_of : &Walk -> &str -> Option (usize, bool)
size_of walk name = (walk.sizes.iter!.rev!.find (s -> s.0 == name)).map (s -> (s.1, s.2))

bind_pattern : &Pattern -> Option (usize, bool) -> &mut Walk -> ()
bind_pattern pattern from walk =
  | pattern is Pattern.Binding name            = bound walk (&name.text) from
  | pattern is Pattern.RefBinding { name, .. } = bound walk (&name.text) from
  | pattern is Pattern.Receiver { binder, .. } = bound walk (&binder.text) from
  | pattern is Pattern.As { name, inner, .. }  =
    bound walk (&name.text) from
    bind_pattern inner from walk
  | pattern is Pattern.Or alternatives         =
    it = alternatives.iter!
    loop
      Some alternative = it.next! else break
      bind_pattern alternative from walk
  | _                                          =
    part = from.map (o -> (o.0, true))
    it = pattern.binders!.into_iter!
    loop
      Some name = it.next! else break
      bound walk (&name) part

bound : &mut Walk -> &str -> Option (usize, bool) -> ()
bound walk name from =
  forget walk name
  walk.locals.push name.to_string!
  | from is Some o = walk.sizes.push (name.to_string!, o.0, o.1)

bind : &mut Walk -> &str -> usize -> bool -> ()
bind walk name at strict = bound walk name $ Some (at, strict)

forget : &mut Walk -> &str -> ()
forget walk name = walk.sizes.retain (s -> s.0 != name)

foreign : &Walk -> &str -> bool
foreign walk text =
  | text.rsplit_once "::" is Some split =
    qualifier = last_segment split.0
    qualifier.chars!.next!.is_some_and (c -> c.is_ascii_uppercase!) and qualifier != "Self" and qualifier != walk.owner
  | _                                   = false

last_segment : &str -> &str
last_segment path = (path.rsplit "::").next!.unwrap_or path
```
