# Linear types

A value of a type marked `@linear` must be consumed exactly once on every path: passed
by value to something that takes it, returned, or taken apart. Rust's affine types
allow a value to be dropped; this check is what refuses that. It is a pass over the
syntax with no types from Lattice, so it reads types off written signatures.
[doc 133, The Pattern Test as a Value](<../../../docs/133 - 135 - The Pattern Test as a Value.md>) is the design, and [doc 90, The Charter Reversal](<../../../docs/90 - 92 - The Charter Reversal.md>) says why a check of this kind is in scope.

`Held` is one live linear value: an id, its binder, its type and where it was bound.
`Callee` is what is known of a function from its signature. `Hand` says whether an
expression's value is being given away or only lent. `Taker` says what a parameter
does with an argument: takes it, borrows it, puts it in a collection, or is generic
and so can promise nothing.

```voltaic
import voltaic_ast.{BinaryOp, Block, CaseArm, ClassMember, ClauseBody, Condition, ConditionOperand, Expr, FieldInit, FnDecl, Guard, Item, Param, Pattern, Program, Span, StrInterpPart, TypeApp, UnaryOp}
import voltaic_diag.Code
import voltaic_lexer.{Trivia, TriviaKind}

import crate.annotate.Unresolved

@derive Debug Clone PartialEq Eq
data Held
  id      usize
  name    String
  ty      String
  wrapped bool
  at      Span

@derive Debug Clone PartialEq Eq
data Callee
  name     String
  owner    (Option String)
  params   (Vec (String, Option String))
  ret      (Option String)
  receiver (Option String)
  generics (Vec String)

@derive Debug Clone Copy PartialEq Eq
data Hand
  = Given
  | Lent

@derive Debug Clone PartialEq Eq
data Taker
  = Takes
  | Lends
  | Collects
  | Generic
    param String
```

`Check` is the walk's state. `types` are the linear types, `ctors` their constructors,
`callees` the known functions, and `held` the values live at this point, or `None`
after the path has left. `log` and `loops` record consumptions for the rules about
branches and loops, and `blocks` is a `Frame` for each labelled block the walk is inside:
its label, the first value it bound, and the held set at each `break` out of it.

```voltaic
data Check
  types   (Vec String)
  ctors   (Vec (String, String))
  callees (Vec Callee)
  held    (Option (Vec Held))
  next    usize
  log     (Vec usize)
  loops   (Vec usize)
  blocks  (Vec Frame)
  found   (Vec Unresolved)

data Frame
  label String
  floor usize
  exits (Vec (Option (Vec Held), Span, String))

type Ends = Vec (Option (Vec Held), Span, String)

UNCONSUMED : &str = "a value of a `@linear` type must be consumed on every path before the path leaves its scope: passed by value to a function that takes it, returned, or destructured by a pattern. Consume it on this path too, or return it so the caller takes the obligation over (#144)."
SINK_HELP : &str = "a generic parameter, a closure or a collection cannot promise to consume what it receives, so a `@linear` value is never handed to one. Pass it to a function whose parameter is the type itself (#144)."
STORE_HELP : &str = "only a `@linear` type may hold a linear value, so the obligation cannot leak into a value that is free to drop it. Mark the container `@linear` too, or consume the value before building it (#144)."
MARK_HELP : &str = "`@linear` goes above a `data` declaration, as in `@linear data Transaction`, and makes every value of that type one that must be consumed on every path (#144)."
```

`check` gathers the types and callees and, when the program has a linear type at all,
checks every function.

```voltaic
pub(crate) check : &Program -> Vec Unresolved
check program =
  mut c = Check
    types: Vec.new!
    ctors: Vec.new!
    callees: Vec.new!
    held: None
    next: 0
    log: Vec.new!
    loops: Vec.new!
    blocks: Vec.new!
    found: Vec.new!
  gather c $ program.items.as_slice!
  | not c.types.is_empty! = check_items c $ program.items.as_slice!
  found = c.found
  found.sort_by_key (u -> (u.span, u.shown.clone!))
  found.dedup_by (a b -> a.span == b.span and a.shown == b.shown)
  found
```

`gather` collects the marked types and every function's signature. A mark on anything
but a `data` declaration is refused.

```voltaic
is_linear_mark : &Trivia -> bool
is_linear_mark t = t.kind == TriviaKind.Attribute and t.text.trim! == "linear"

gather : &mut Check -> &[Item] -> ()
gather c items =
  it = items.iter!
  loop
    Some item = it.next! else break
    marked = (voltaic_ast.leading item).iter!.any is_linear_mark
    | item is Item.Data d and marked =
      c.types.push d.name.text.clone!
      each = d.constructors.iter!
      loop
        Some k = each.next! else break
        c.ctors.push (k.name.text.clone!, d.name.text.clone!)
    | marked                         = c.found.push $ misplaced $ item.span!
    | item is Item.Fn f              = c.callees.push $ callee_of f None
    | item is Item.Instance block    =
      each = block.members.iter!
      loop
        Some member = each.next! else break
        | member is ClassMember.Method f = c.callees.push $ callee_of f $ Some $ block.target.head.text.clone!
    | item is Item.Module m          = gather c $ m.items.as_deref!.unwrap_or_default!

misplaced : Span -> Unresolved
misplaced span = Unresolved
  name: MARK_HELP.to_string!
  shown: "`@linear` marks a `data` declaration".to_string!
  span: span
  code: Code.LinearValue
  related: Vec.new!

is_receiver : &Param -> bool
is_receiver p =
  named = p.name.text.trim!
  named == "self" or named == "&self" or named == "&mut self"

is_receiver_pattern : &Pattern -> bool
is_receiver_pattern (Pattern.Receiver { .. }) = true
is_receiver_pattern _ = false

callee_of : &FnDecl -> Option String -> Callee
callee_of f owner =
  receiver = (f.sig.params.first!.filter (p -> is_receiver p)).map (p -> p.name.text.clone!)
  params : Vec (String, Option String) = ((f.sig.params.iter!.filter (p -> not is_receiver p)).map (p -> (p.name.text.clone!, p.ty.as_ref!.map (t -> t.text.clone!)))).collect!
  owned =
    | owner.is_some! = owner
    | _              = f.owner.as_ref!.map (o -> o.text.clone!)
  Callee
    name: f.name.text.clone!
    owner: owned
    params: params
    ret: f.sig.ret.as_ref!.map (t -> t.text.clone!)
    receiver: receiver
    generics: f.sig.generics.clone!
```

`check_fn` checks one function clause by clause. Each parameter of a linear type is
bound as held, the body is walked, and `close_scope` reports whatever is still held at
the end.

```voltaic
check_items : &mut Check -> &[Item] -> ()
check_items c items =
  it = items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f           = check_fn c f
    | item is Item.Instance block =
      each = block.members.iter!
      loop
        Some member = each.next! else break
        | member is ClassMember.Method f = check_fn c f
    | item is Item.Test t         =
      c.held = Some $ Vec.new!
      c.loops = Vec.new!
      c.blocks = Vec.new!
      mark = c.next
      walk_block_from c (&t.body) Hand.Given mark "the end of this test"
    | item is Item.Module m       =
      | &m.items is Some inner = check_items c $ inner.as_slice!
    | _                           = ()

check_fn : &mut Check -> &FnDecl -> ()
check_fn c f =
  closing = format "the end of `{f.name.text}`"
  params : Vec (&Param) = (f.sig.params.iter!.filter (p -> not is_receiver p)).collect!
  it = f.clauses.iter!
  loop
    Some clause = it.next! else break
    c.held = Some $ Vec.new!
    c.loops = Vec.new!
    c.blocks = Vec.new!
    mark = c.next
    patterns : Vec (&Pattern) = (clause.patterns.iter!.filter (p -> not is_receiver_pattern p)).collect!
    mut at = 0
    loop
      | at >= patterns.len! or at >= params.len!                                            =
        break
      | &params[at].ty is Some written and linear_type c (&written.text) None is Some found = bind_pattern c patterns[at] found.0 found.1
      at += 1
    wheres = clause.wheres.iter!
    loop
      Some stmt = wheres.next! else break
      walk_statement c $ &stmt.expr
    | &clause.body is ClauseBody.Plain block  = walk_block_from c block Hand.Given mark $ closing
    | &clause.body is ClauseBody.Guarded rows =
      walk_rows c rows.as_slice! Hand.Given f.span
      end = rows.last!.map_or f.span (r -> r.span)
      close_scope c mark end $ closing
```

The walkers. `walk_block_from` walks a block's statements and closes the scope the
block opened. `walk_expr` dispatches on the expression form, passing down whether the
value is given or lent.

```voltaic
walk_block : &mut Check -> &Block -> Hand -> ()
walk_block c block how =
  mark = c.next
  walk_block_from c block how mark "the end of the block it is bound in"

walk_block_from : &mut Check -> &Block -> Hand -> usize -> &str -> ()
walk_block_from c block how mark closing =
  last = block.stmts.len!
  at   = 0
  it = block.stmts.iter!
  loop
    Some stmt = it.next! else break
    at += 1
    | at == last and not stmt.expr.is_statement_form! = walk_expr c (&stmt.expr) how
    | _                                               = walk_statement c $ &stmt.expr
  end = block.stmts.last!.map_or block.span (s -> s.span)
  close_scope c mark end closing

walk_statement : &mut Check -> &Expr -> ()
walk_statement c e =
  | e.is_statement_form!  =
    walk_expr c e Hand.Given
    ()
  | held_of c e is Some h =
    who = described $ &h
    report c (&h) (format "{who} is discarded here") e.span! UNCONSUMED
    consume c h.id
    ()
  | _                     =
    found = yield_of c e
    walk_expr c e Hand.Given
    | found is Some kind =
      ty = kind.0
      note c (format "this discards the linear `{ty}` it returns") e.span! UNCONSUMED $ Vec.new!
    ()

walk_expr : &mut Check -> &Expr -> Hand -> ()
walk_expr c e how =
  | e is Expr.Ident i                                                                                                                                  =
    | how == Hand.Given and lookup c (&i.text) is Some h = consume c h.id
  | e is Expr.Paren { inner, .. } or Expr.Ascribe { inner, .. } or Expr.Cast { inner, .. } or Expr.ModeAscribe { inner, .. }                           = walk_expr c inner how
  | e is Expr.Is { inner, .. }                                                                                                                         = walk_expr c inner Hand.Lent
  | e is Expr.Call { callee, args, .. }                                                                                                                = walk_call c callee $ args.as_slice!
  | e is Expr.Dot { recv, name, args, .. }                                                                                                             = walk_method c recv (&name.text) $ args.as_slice!
  | e is Expr.Field { recv, .. }                                                                                                                       = walk_expr c recv Hand.Lent
  | e is Expr.Index { recv, index, .. }                                                                                                                =
    walk_expr c recv Hand.Lent
    walk_expr c index Hand.Given
  | e is Expr.Binary { op, lhs, rhs, .. }                                                                                                              =
    side =
      | op.compare_method!.is_some! or *op == BinaryOp.And or *op == BinaryOp.Or = Hand.Lent
      | _                                                                        = Hand.Given
    walk_expr c lhs side
    walk_expr c rhs side
  | e is Expr.UserBinary { lhs, rhs, .. }                                                                                                              =
    walk_expr c lhs Hand.Given
    walk_expr c rhs Hand.Given
  | e is Expr.Over { function, place, .. }                                                                                                             =
    walk_expr c function Hand.Given
    walk_expr c place Hand.Given
  | e is Expr.Unary { op, operand, .. }                                                                                                                =
    | *op == UnaryOp.Neg or *op == UnaryOp.Not = walk_expr c operand Hand.Given
    | _                                        = walk_expr c operand Hand.Lent
  | e is Expr.Lambda { .. } or Expr.AsyncBlock { .. }                                                                                                  = captured c e
  | e is Expr.Block { label = Some name, body, .. }                                                                                                    = walk_labelled c name body how e.span!
  | e is Expr.UnsafeBlock { body, .. } or Expr.TryBlock { body, .. } or Expr.BindBlock { body, .. } or Expr.Do { body, .. } or Expr.Block { body, .. } = walk_block c body how
  | e is Expr.StrInterp { parts, .. }                                                                                                                  =
    it = parts.iter!
    loop
      Some part = it.next! else break
      | part is StrInterpPart.Interp { expr, .. } = walk_expr c expr Hand.Lent
  | e is Expr.Tuple { items, .. }                                                                                                                      = put_all c items.as_slice! "is put into a tuple, which is not linear" STORE_HELP
  | e is Expr.List { items, .. }                                                                                                                       = put_all c items.as_slice! "is put into a collection, which cannot promise to consume it" SINK_HELP
  | e is Expr.ArrayRepeat { value, count, .. }                                                                                                         =
    put c value false "is put into a collection, which cannot promise to consume it" SINK_HELP
    walk_expr c count Hand.Given
  | e is Expr.BinaryBuild { fields, tail, .. }                                                                                                         =
    it = fields.iter!
    loop
      Some field = it.next! else break
      walk_expr c (&field.value) Hand.Given
    | tail is Some rest = walk_expr c rest Hand.Lent
  | e is Expr.Comprehension { element, .. }                                                                                                            = put c element false "is put into a collection, which cannot promise to consume it" SINK_HELP
  | e is Expr.Record { head, fields, base, .. }                                                                                                        = walk_record c head fields.as_slice! $ base.as_deref!
  | e is Expr.If { condition, then_block, r#otherwise, .. }                                                                                            = walk_if c condition then_block r#otherwise.as_ref! e.span! how
  | e is Expr.Case { scrutinee, arms, .. }                                                                                                             = walk_case c scrutinee arms.as_slice! how
  | e is Expr.Ladder { rows, .. }                                                                                                                      = walk_rows c rows.as_slice! how $ e.span!
  | e is Expr.Try { inner, .. }                                                                                                                        =
    walk_expr c inner Hand.Given
    exit_all c e.span! "this `?`, so the path that propagates a failure here drops it" 0
  | e is Expr.Binding b                                                                                                                                = walk_binding c b
  | e is Expr.Item { item, .. }                                                                                                                        = nested c item
  | e is Expr.Return { value, .. }                                                                                                                     =
    | value is Some v = walk_expr c v Hand.Given
    exit_all c e.span! "this `return`, so the path that returns here drops it" 0
    c.held = None
  | e is Expr.Break { value, label, .. }                                                                                                               =
    | value is Some v = walk_expr c v Hand.Given
    target = label.as_ref!.and_then (name -> c.blocks.iter!.rposition (f -> f.label == *name))
    | target is Some at = leave_block c at e.span!
    | _                 =
      floor = c.loops.last!.copied!.unwrap_or c.next
      exit_all c e.span! "this `break`, so the path that leaves the loop here drops it" floor
    c.held = None
  | e is Expr.Continue { .. }                                                                                                                          =
    floor = c.loops.last!.copied!.unwrap_or c.next
    exit_all c e.span! "this `continue`, so the path that starts the next turn of the loop here drops it" floor
    c.held = None
  | e is Expr.Draw { value, .. } or Expr.Await { value, .. }                                                                                           = walk_expr c value Hand.Given
  | e is Expr.Assign { target, value, .. }                                                                                                             = walk_assign c target value
  | e is Expr.For { source, body, .. }                                                                                                                 =
    walk_expr c source Hand.Given
    walk_loop c body
  | e is Expr.Loop { body, .. }                                                                                                                        = walk_loop c body
  | e is Expr.MacroCall { name, args, .. }                                                                                                             =
    | name == "vec" = put_all c args.as_slice! "is put into a collection, which cannot promise to consume it" SINK_HELP
    | _             =
      it = args.iter!
      loop
        Some arg = it.next! else break
        walk_expr c arg Hand.Lent
  | e is Expr.RustHatch { code, .. }                                                                                                                   = hatch c code
  | _                                                                                                                                                  = ()
```

At a call, each argument is handed over with `give` according to the `Taker` its
parameter's written type implies: a reference lends, a generic parameter or a
collection is refused because neither can promise to consume, and anything else takes.
`drop` and `forget` count as generic, so they do not consume a linear value.

```voltaic
walk_call : &mut Check -> &Expr -> &[Expr] -> ()
walk_call c callee args =
  | callee is Expr.Field { recv, name, .. } =
    walk_method c recv (&name.text) args
    ()
  | _                                       =
    walk_expr c callee Hand.Lent
    | path_text callee is Some target =
      last = last_segment $ &target
      | last == "Ok" or last == "Some" or last == "Err" or (owner_of c last).is_some! =
        it = args.iter!
        loop
          Some arg = it.next! else break
          walk_expr c arg Hand.Given
        ()
      | starts_upper last                                                             =
        what = format "is put into a field of `{last}`, which is not linear"
        put_all c args what STORE_HELP
        ()
      | _                                                                             =
        found = find_callee c $ &target
        takers : Vec Taker = ((0..args.len!).map (at -> taker_of found.as_ref! at $ &target)).collect!
        it = args.iter!.zip takers
        loop
          Some pair = it.next! else break
          give c pair.0 pair.1 $ &target
        ()
      ()
    | _                               =
      it = args.iter!
      loop
        Some arg = it.next! else break
        walk_expr c arg Hand.Given
      ()
    ()

walk_method : &mut Check -> &Expr -> &str -> &[Expr] -> ()
walk_method c recv name args =
  owner  = held_of c recv
  member = find_member c name $ owner.as_ref!.map (h -> h.ty.as_str!)
  | &owner is Some h =
    | member.as_ref!.is_some_and (m -> m.receiver.as_ref!.is_some_and (r -> not r.trim!.starts_with '&')) = consume c h.id
  | _                = walk_expr c recv Hand.Given
  collects           = member.is_none! and (name == "push" or name == "push_back" or name == "push_front" or name == "insert")
  takers : Vec Taker = ((0..args.len!).map (at -> method_taker collects member.as_ref! at name)).collect!
  it = args.iter!.zip takers
  loop
    Some pair = it.next! else break
    give c pair.0 pair.1 name

method_taker : bool -> Option (&Callee) -> usize -> &str -> Taker
method_taker collects member at name =
  | collects = Taker.Collects
  | _        = taker_of member at name

give : &mut Check -> &Expr -> Taker -> &str -> ()
give c arg taker target =
  | held_of c arg is Some h =
    who = described $ &h
    | taker is Taker.Lends             = ()
    | taker is Taker.Takes             = consume c h.id
    | taker is Taker.Collects          =
      report c (&h) (format "{who} is put into a collection by `{target}`, which cannot promise to consume it") arg.span! SINK_HELP
      consume c h.id
    | taker is Taker.Generic { param } =
      shown =
        | param.is_empty! = format "{who} is passed to `{target}`, whose parameter is generic, so it cannot promise to consume it"
        | _               = format "{who} is passed to `{target}`'s parameter `{param}`, whose type is generic, so it cannot promise to consume it"
      report c (&h) shown arg.span! SINK_HELP
      consume c h.id
    ()
  | _                       =
    walk_expr c arg Hand.Given
    ()

taker_of : Option (&Callee) -> usize -> &str -> Taker
taker_of found at target =
  | found is Some k                                                                                    =
    | k.params.get at is Some param = written_taker (&param.0) param.1.as_deref! $ k.generics.as_slice!
    | _                             = Taker.Takes
  | target == "drop" or target.ends_with "::drop" or target == "forget" or target.ends_with "::forget" = Taker.Generic param: String.new!
  | _                                                                                                  = Taker.Takes

written_taker : &str -> Option (&str) -> &[String] -> Taker
written_taker param ty generics =
  | ty is Some text =
    trimmed  = text.trim!
    bare     = trimmed.chars!.all (ch -> char.is_alphanumeric ch or ch == '_')
    declared = generics.iter!.any (g -> (g.split (ch -> not (char.is_alphanumeric ch or ch == '_'))).next! == Some trimmed)
    | trimmed.starts_with '&'                                                      = Taker.Lends
    | trimmed.starts_with "impl " or bare and (TypeApp.is_var trimmed or declared) = Taker.Generic param: param.to_string!
    | _                                                                            = Taker.Takes
  | _               = Taker.Takes
```

A linear value stored in a record is allowed only when the record's own type is
linear; `put` enforces that.

```voltaic
walk_record : &mut Check -> &Expr -> &[FieldInit] -> Option (&Expr) -> ()
walk_record c head fields base =
  named   = path_text head
  allowed = (named.as_ref!.and_then (n -> owner_of c $ last_segment n)).is_some!
  what    = format "is put into a field of `{(named.clone!.unwrap_or_default!)}`, which is not linear"
  it = fields.iter!
  loop
    Some field = it.next! else break
    | &field.value is Some value = put c value allowed what STORE_HELP
    | _                          = put c (&Expr.Ident field.name.clone!) allowed what STORE_HELP
  | base is Some spread = walk_expr c spread Hand.Given

put_all : &mut Check -> &[Expr] -> &str -> &str -> ()
put_all c items what help =
  it = items.iter!
  loop
    Some item = it.next! else break
    put c item false what help

put : &mut Check -> &Expr -> bool -> &str -> &str -> ()
put c value allowed what help =
  | not allowed and held_of c value is Some h =
    who = described $ &h
    report c (&h) (format "{who} {what}") value.span! help
    consume c h.id
    ()
  | _                                         =
    found = yield_of c value
    walk_expr c value Hand.Given
    | not allowed and found is Some kind =
      ty = kind.0
      note c (format "a linear `{ty}` {what}") value.span! help $ Vec.new!
    ()
```

Branches. Each branch starts from the same held set, and `merge` requires every branch
that continues to have consumed the same values. A value consumed in one branch and not
another is reported at the branch that kept it.

```voltaic
walk_if : &mut Check -> &Condition -> &Block -> Option (&Block) -> Span -> Hand -> ()
walk_if c condition then_block otherwise at how =
  mark    = c.next
  binds   = walk_condition c condition
  skipped = c.held.clone!
  bind_all c binds
  walk_block_from c then_block how mark "the end of the block it is bound in"
  mut ends : Ends = Vec.new!
  ends.push (c.held.clone!, then_block.span, "this branch".to_string!)
  c.held = skipped
  | otherwise is Some block =
    walk_block c block how
    ends.push (c.held.clone!, block.span, "this branch".to_string!)
  | _                       = ends.push (c.held.clone!, at, "the path that skips the `if`".to_string!)
  merge c ends "`if`"

walk_condition : &mut Check -> &Condition -> Vec (Pattern, (String, bool))
walk_condition c condition =
  binds : Vec (Pattern, (String, bool)) = Vec.new!
  it = condition.operands.iter!
  loop
    Some operand = it.next! else break
    | operand is ConditionOperand.Expr held                   = walk_expr c held Hand.Lent
    | operand is ConditionOperand.Pattern { pattern, source } =
      | yield_of c source is Some found = binds.push (pattern.clone!, found)
      walk_expr c source Hand.Given
  binds

bind_all : &mut Check -> Vec (Pattern, (String, bool)) -> ()
bind_all c binds =
  it = binds.iter!
  loop
    Some bound = it.next! else break
    bind_pattern c (&bound.0) bound.1.0.clone! bound.1.1

walk_case : &mut Check -> &Expr -> &[CaseArm] -> Hand -> ()
walk_case c scrutinee arms how =
  found = yield_of c scrutinee
  walk_expr c scrutinee Hand.Given
  start           = c.held.clone!
  mut ends : Ends = Vec.new!
  it = arms.iter!
  loop
    Some arm = it.next! else break
    c.held = start.clone!
    mark = c.next
    | &found is Some kind and not is_wildcard (&arm.pattern) = bind_pattern c (&arm.pattern) kind.0.clone! kind.1
    walk_guard c $ arm.r#guard.as_ref!
    walk_expr c (&arm.body) how
    close_scope c mark arm.body.span! "the end of this arm"
    ends.push (c.held.clone!, arm.span, "this arm".to_string!)
  | ends.is_empty! =
    c.held = start
    ()
  | _              =
    merge c ends "`case`"
    ()

walk_guard : &mut Check -> Option (&Condition) -> ()
walk_guard c guard =
  | guard is Some cond =
    _ = walk_condition c cond

walk_rows : &mut Check -> &[Guard] -> Hand -> Span -> ()
walk_rows c rows how at =
  start           = c.held.clone!
  mut ends : Ends = Vec.new!
  total           = false
  it = rows.iter!
  loop
    Some row = it.next! else break
    c.held = start.clone!
    mark = c.next
    | &row.condition is Some cond =
      binds = walk_condition c cond
      bind_all c binds
    | _                           =
      total = true
    walk_block_from c (&row.body) how mark "the end of the block it is bound in"
    ends.push (c.held.clone!, row.span, "this row".to_string!)
  | not total = ends.push (start, at, "the path where no row matches".to_string!)
  merge c ends "ladder"
```

`walk_loop` walks a loop's body with the loop's start recorded in `loops`, which is the
floor a `break` or `continue` closes its scope to, and afterwards removes from the held
set whatever the body consumed. Assigning over a held value drops the old one, which
`overwritten` reports.

`walk_labelled` walks a labelled block, the early exit Voltaic 4 keeps in place of `return`
(#526). A `break 'label` out of it (`leave_block`) reports what the block bound and still
holds, as a `return` reports everything, and keeps what was held before the block as one
more way out of it; the block's end merges every way out with its own, so a value consumed
on one path and not on another is refused as it is after a ladder.

```voltaic
walk_loop : &mut Check -> &Block -> ()
walk_loop c body =
  before = c.held.clone!
  logged = c.log.len!
  c.loops.push c.next
  walk_block c body Hand.Given
  _ = c.loops.pop!
  gone : Vec usize = (c.log.iter!.skip logged).copied!.collect!
  c.held = before.map (list -> (list.into_iter!.filter (h -> not gone.contains (&h.id))).collect!)

walk_labelled : &mut Check -> &str -> &Block -> Hand -> Span -> ()
walk_labelled c name body how at =
  c.blocks.push (Frame label: name.to_string! floor: c.next exits: Vec.new!)
  walk_block c body how
  | c.blocks.pop! is Some frame =
    ends = frame.exits
    ends.push (c.held.clone!, at, "the block".to_string!)
    merge c ends "labelled block"

leave_block : &mut Check -> usize -> Span -> ()
leave_block c at span =
  floor = c.blocks[at].floor
  exit_all c span "this `break`, so the path that leaves the block here drops it" floor
  kept : Option (Vec Held) = c.held.clone!.map (list -> (list.into_iter!.filter (h -> h.id < floor)).collect!)
  c.blocks[at].exits.push (kept, span, "this `break`".to_string!)

walk_binding : &mut Check -> &voltaic_ast.Binding -> ()
walk_binding c b =
  written = b.ty.as_ref!.and_then (t -> linear_type c (&t.text) None)
  found   = yield_of c $ &b.value
  walk_expr c (&b.value) Hand.Given
  | &b.r#otherwise is Some block =
    after = c.held.clone!
    walk_block c block Hand.Given
    c.held = after
  kind =
    | written.is_some! = written
    | _                = found
  | kind is Some k = bind_pattern c (&b.pattern) k.0 k.1

walk_assign : &mut Check -> &Expr -> &Expr -> ()
walk_assign c target value =
  found = yield_of c value
  | target is Expr.Ident i =
    walk_expr c value Hand.Given
    overwritten c (&i.text) $ target.span!
    | found is Some kind = bind c (&i.text) kind.0 kind.1 i.span
    ()
  | _                      =
    put c value false "is put into a field, which is not linear" STORE_HELP
    walk_expr c target Hand.Lent
    ()

overwritten : &mut Check -> &str -> Span -> ()
overwritten c named at =
  | lookup c named is Some old =
    who = described $ &old
    report c (&old) (format "{who} is overwritten here while still held, which drops it") at UNCONSUMED
    consume c old.id
    ()
  | _                          = ()

bind_pattern : &mut Check -> &Pattern -> String -> bool -> ()
bind_pattern c pattern ty wrapped =
  | pattern is Pattern.Binding name and not starts_upper (&name.text)                                                      = bind c (&name.text) ty wrapped name.span
  | pattern is Pattern.As { name, .. }                                                                                     = bind c (&name.text) ty wrapped name.span
  | pattern is Pattern.Wildcard _                                                                                          = note c (format "`_` discards a linear `{ty}` without consuming it") pattern.span! UNCONSUMED $ Vec.new!
  | pattern is Pattern.Apply { path, args, .. } and wrapped and (last_segment path == "Ok" or last_segment path == "Some") =
    | args.as_slice! is [inner] = bind_pattern c inner ty false
  | _                                                                                                                      = ()

is_wildcard : &Pattern -> bool
is_wildcard (Pattern.Wildcard _) = true
is_wildcard _ = false

merge : &mut Check -> Ends -> &str -> ()
merge c ends construct =
  live : Vec (Vec Held, Span, String) = (ends.into_iter!.filter_map (one -> one.0.map (list -> (list, one.1, one.2)))).collect!
  | live.is_empty! =
    c.held = None
    ()
  | _              =
    kept : Vec Held = Vec.new!
    it = live.iter!
    loop
      Some branch = it.next! else break
      label = &branch.2
      each = branch.0.iter!
      loop
        Some h = each.next! else break
        everywhere = live.iter!.all (other -> other.0.iter!.any (o -> o.id == h.id))
        | everywhere and not kept.iter!.any (k -> k.id == h.id) = kept.push h.clone!
        | not everywhere                                        =
          who = described h
          report c h (format "{who} is consumed on another path through this {construct} but still held at the end of {label}, which drops it") branch.1 UNCONSUMED
          c.log.push h.id
    c.held = Some kept
    ()
```

A nested item is checked on its own. A closure that mentions a held value captures it,
which is refused like any other sink.

```voltaic
nested : &mut Check -> &Item -> ()
nested c item =
  saved  = c.held.clone!
  loops  = c.loops.clone!
  blocks = std.mem.take $ &mut c.blocks
  check_items c $ std.slice.from_ref item
  c.held = saved
  c.loops = loops
  c.blocks = blocks

captured : &mut Check -> &Expr -> ()
captured c e =
  names = RefCell.new $ Vec.new!
  copy  = e.clone!
  crate.visit.rewrite_expr (&mut copy) (Pass.Mentions $ &names)
  mentioned : Vec String = (names.into_inner!.into_iter!.map (n -> n.0)).collect!
  | &c.held is Some list =
    caught : Vec Held = (list.iter!.filter (h -> mentioned.contains (&h.name))).cloned!.collect!
    it = caught.iter!
    loop
      Some h = it.next! else break
      who = described h
      report c h (format "{who} is captured by a closure, which cannot promise to consume it") e.span! SINK_HELP
      consume c h.id
    ()
  | _                    = ()

hatch : &mut Check -> &str -> ()
hatch c code =
  | &c.held is Some list =
    named : Vec usize = ((list.iter!.filter (h -> (code.split (ch -> not (char.is_alphanumeric ch or ch == '_'))).any (w -> w == h.name))).map (h -> h.id)).collect!
    it = named.into_iter!
    loop
      Some id = it.next! else break
      consume c id
    ()
  | _                    = ()
```

`exit_all` handles a `return` or a `?`: everything still held where the path leaves is
reported. `close_scope` does the same for the values bound since a mark.

```voltaic
exit_all : &mut Check -> Span -> &str -> usize -> ()
exit_all c at what floor =
  | &c.held is Some list =
    left : Vec Held = (list.iter!.filter (h -> h.id >= floor)).cloned!.collect!
    it = left.iter!
    loop
      Some h = it.next! else break
      who = described h
      report c h (format "{who} is still held at {what}") at UNCONSUMED
    ()
  | _                    = ()

close_scope : &mut Check -> usize -> Span -> &str -> ()
close_scope c mark at closing =
  | &c.held is Some list =
    left : Vec Held = (list.iter!.filter (h -> h.id >= mark)).cloned!.collect!
    it = left.iter!
    loop
      Some h = it.next! else break
      who = described h
      report c h (format "{who} is still held at {closing}, which drops it") at UNCONSUMED
      consume c h.id
    ()
  | _                    = ()
```

What an expression yields: `yield_of` says whether evaluating it produces a new linear
value, from a constructor, a call whose signature returns one, or a block's tail.

```voltaic
yield_of : &Check -> &Expr -> Option (String, bool)
yield_of c (Expr.Ident i) = (~lookup c $ &i.text).map (h -> (h.ty, h.wrapped))
yield_of c (Expr.Paren { inner, .. }) = yield_of c inner
yield_of c (Expr.Ascribe { ty, .. }) = linear_type c (&ty.text) None
yield_of c (Expr.Try { inner, .. }) = ((yield_of c inner).filter (k -> k.1)).map (k -> (k.0, false))
yield_of c (Expr.Record { head, .. }) = ((path_text head).and_then (n -> owner_of c $ last_segment $ &n)).map (t -> (t, false))
yield_of c (Expr.Call { callee, args, .. }) = ~yield_of_call c callee $ args.as_slice!
yield_of c (Expr.Dot { name, .. }) = (find_member c (&name.text) None).and_then (m -> returned c $ &m)
yield_of c (Expr.Block { body, .. } or Expr.UnsafeBlock { body, .. } or Expr.Do { body, .. } or Expr.If { then_block = body, .. }) = tail_yield c body
yield_of c (Expr.Case { arms, .. }) = arms.first!.and_then (a -> yield_of c $ &a.body)
yield_of c (Expr.Ladder { rows, .. }) = rows.first!.and_then (r -> tail_yield c $ &r.body)
yield_of _ _ = None

tail_yield : &Check -> &Block -> Option (String, bool)
tail_yield c block = block.stmts.last!.and_then (s -> yield_of c $ &s.expr)

yield_of_call : &Check -> &Expr -> &[Expr] -> Option (String, bool)
yield_of_call c callee args =
  | callee is Expr.Field { name, .. } = (find_member c (&name.text) None).and_then (m -> returned c $ &m)
  | _                                 =
    target = path_text callee
    last   = last_segment $ &target
    | last == "Ok" or last == "Some" = (args.first!.and_then (a -> yield_of c a)).map (k -> (k.0, true))
    | owner_of c last is Some ty     = Some (ty, false)
    | _                              = (~find_callee c $ &target).and_then (k -> returned c $ &k)

returned : &Check -> &Callee -> Option (String, bool)
returned c k =
  | &k.ret is Some ret = ~linear_type c ret $ k.owner.as_deref!
  | _                  = None
```

Lookups over the gathered tables.

```voltaic
linear_type : &Check -> &str -> Option (&str) -> Option (String, bool)
linear_type c text owner = 'done
  trimmed = text.trim!
  | trimmed.starts_with '&' = None
  | _                       =
    words : Vec (&str) = ((trimmed.split (ch -> not (char.is_alphanumeric ch or ch == '_'))).filter (w -> not w.is_empty!)).collect!
    first = words.first!
    head = resolved first owner
    | c.types.contains (&head)                                      =
      break 'done Some (head, false)
    | (*first == "Result" or *first == "Option") and words.len! > 1 =
      inner = resolved words[1] owner
      | c.types.contains (&inner) =
        break 'done Some (inner, true)
    None

resolved : &str -> Option (&str) -> String
resolved word owner =
  | word == "Self" and owner is Some named = named.to_string!
  | _                                      = word.to_string!

owner_of : &Check -> &str -> Option String
owner_of c named =
  | c.types.iter!.any (t -> t == named) = Some $ named.to_string!
  | _                                   = (c.ctors.iter!.find (k -> k.0 == named)).map (k -> k.1.clone!)

find_callee : &Check -> &str -> Option Callee
find_callee c target =
  pair = target.rsplit_once "::"
  named =
    | pair is Some p = p.1
    | _              = target
  owner : Option (&str) = pair.map (p -> last_segment p.0)
  (c.callees.iter!.find (k -> k.name == named and k.owner.as_deref! == owner)).cloned!

find_member : &Check -> &str -> Option (&str) -> Option Callee
find_member c named owner = (c.callees.iter!.find (k -> k.name == named and k.receiver.is_some! and (owner.is_none! or k.owner.as_deref! == owner))).cloned!

path_text : &Expr -> Option String
path_text (Expr.Ident i) = Some $ i.text.clone!
path_text (Expr.Path { text, .. }) = Some $ text.clone!
path_text (Expr.Paren { inner, .. }) = path_text inner
path_text _ = None

last_segment : &str -> &str
last_segment path = (path.rsplit "::").next!.unwrap_or path

starts_upper : &str -> bool
starts_upper word = word.chars!.next!.is_some_and char.is_uppercase
```

The held set: find a value by the name an expression mentions, mark one consumed, bind
a new one, and report.

```voltaic
held_of : &Check -> &Expr -> Option Held
held_of c (Expr.Paren { inner, .. }) = held_of c inner
held_of c (Expr.Ident i) = ~lookup c $ &i.text
held_of _ _ = None

lookup : &Check -> &str -> Option Held
lookup c named =
  | &c.held is Some list = (list.iter!.rev!.find (h -> h.name == named)).cloned!
  | _                    = None

consume : &mut Check -> usize -> ()
consume c id =
  | &mut c.held is Some list = list.retain (h -> h.id != id)
  c.log.push id

bind : &mut Check -> &str -> String -> bool -> Span -> ()
bind c named ty wrapped at =
  id = c.next
  c.next += 1
  | &mut c.held is Some list = list.push (Held id: id name: named.to_string! ty: ty wrapped: wrapped at: at)

described : &Held -> String
described h =
  | h.wrapped = format "`{h.name}`, which holds a linear `{h.ty}`,"
  | _         = format "`{h.name}`, a linear `{h.ty}`,"

report : &mut Check -> &Held -> String -> Span -> &str -> ()
report c h shown at help = note c shown at help $ vec (h.at, format "`{h.name}` is bound here")

note : &mut Check -> String -> Span -> &str -> Vec (Span, String) -> ()
note c shown at help related = c.found.push (Unresolved name: help.to_string! shown: shown span: at code: Code.LinearValue related: related)
```
