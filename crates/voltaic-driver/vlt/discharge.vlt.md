# Absence and failure, discharged or propagated

Two rewrites live here, and both concern a value that is an `Option` or a `Result`.
*Discharging* is what the operators that end such a value lower to: `else`, `.must` and
the reify operator. *Propagating* is the `?` a module that opted in does not have to
write: a call known to be fallible gets one. [doc 26, Catch, Optional Chaining and Try Blocks](<../../../docs/26 - 28 - Catch, Optional Chaining and Try Blocks.md>) describes the operators and
[doc 105, Inferred Error Unions](<../../../docs/105 - 107 - Inferred Error Unions.md>) the errors that propagation produces.

`Plan` is the discharging walk's state: which names are fallible, the shape each known
method returns, the shape Lattice found at each span, and the refusals.

```voltaic
import voltaic_ast.Span
import voltaic_lattice.{Lowering, Outcome, Store, Ty}

@derive Debug PartialEq Eq
pub data Plan
  pub known   (Vec (String, bool))
  pub methods (Vec (String, u8))
  pub typed   (std.collections.BTreeMap Span u8)
  pub found   (RefCell (Vec (Span, Code, String)))
```

`discharge` runs the walk and returns its refusals.

```voltaic
pub(crate) discharge : &mut Program -> &Declarations -> &Store -> &Outcome -> Vec Unresolved
discharge program declared store outcome =
  plan = Plan
    known: known_with program declared
    methods: methods_with declared
    typed: typed_shapes store outcome
    found: RefCell.new $ Vec.new!
  crate.visit.rewrite_program program (Pass.Discharge $ &plan)
  open : Vec Unresolved = (plan.found.into_inner!.into_iter!.map (w -> refusal w.0 w.1 w.2)).collect!
  open.sort_by_key (u -> u.span)
  open

refusal : Span -> Code -> String -> Unresolved
refusal span code shown = Unresolved name: "else".to_string! shown: shown span: span code: code related: Vec.new!
```

The tables of standard names whose shape is known without a signature. A shape is a
small number that tells a `Result` from an `Option` from a method whose result is not
known.

```voltaic
STD_FAILS : &[&str]
STD_FAILS = &["parse", "try_into", "try_from", "from_utf8", "read_to_string"]

CARRIER_METHODS : &[&str]
CARRIER_METHODS = &["unwrap_or", "unwrap_or_else", "unwrap_or_default", "is_some_and", "is_some", "is_none", "is_ok", "is_err", "is_ok_and", "map_or", "map_or_else", "map", "and_then", "ok_or", "ok_or_else", "ok", "err", "copied", "cloned", "expect", "unwrap", "filter", "or", "or_else", "map_err", "unwrap_err"]

CHAIN_RESULT : &[&str]
CHAIN_RESULT = &["map_err", "ok_or", "ok_or_else"]

CHAIN_OPTION : &[&str]
CHAIN_OPTION = &["ok"]

STD_ABSENT : &[&str]
STD_ABSENT = &["pop", "first", "last", "get", "find", "position", "next", "strip_prefix", "strip_suffix", "split_once", "checked_add", "checked_sub", "checked_mul", "checked_div", "to_digit"]
```

How the plan's tables are filled: from Lattice's outcome, from the declarations, and
from the program's own signatures. A free function with no written return type counts by
the shape its clauses' tails build, `Ok` or `Err` for a `Result` and `Some` for an
`Option`, since its error union is inferred from the very `?` this table decides (#784). An `async` function of the file is left out of them
(`async_names`): a call to it is a future, which only an await resolves to the `Result`, so
the call itself never propagates (#764).

```voltaic
typed_shapes : &Store -> &Outcome -> std.collections.BTreeMap Span u8
typed_shapes store outcome =
  found = std.collections.BTreeMap.new!
  it = store.expressions!.iter!
  loop
    Some held = it.next! else break
    found.insert held.0 (shape_of $ &outcome.resolved (&held.1))
  found

shape_of : &Ty -> u8
shape_of ty =
  | ty is Ty.Con { name, .. } and name == "Result" = 1
  | ty is Ty.Con { name, .. } and name == "Option" = 2
  | _                                              = 0

methods_in : &Declarations -> Vec (String, u8)
methods_in declared =
  found : Vec (String, u8) = Vec.new!
  it = declared.members.iter!
  loop
    Some m = it.next! else break
    | m.kind != MemberKind.Method = ()
    | _                           =
      shape = shape_of $ &m.ty
      | found.iter!.position (f -> f.0 == m.name) is Some at =
        | found[at].1 != shape =
          found[at].1 = 3
      | _                                                    = found.push (m.name.clone!, shape)
  found

method_shape : &Plan -> &Expr -> Option u8
method_shape plan e =
  | e is Expr.Paren { inner, .. } = ~method_shape plan inner.as_ref!
  | e is Expr.Dot { name, .. }    =
    | plan.methods.iter!.find (f -> f.0 == name.text) is Some held = Some held.1
    | STD_FAILS.contains (&name.text.as_str!)                      = Some 1
    | STD_ABSENT.contains (&name.text.as_str!)                     = Some 2
    | _                                                            = Some 3
  | _                             = None

known_with : &Program -> &Declarations -> Vec (String, bool)
known_with program declared =
  found        = known_in program
  asynchronous = async_names program
  it = declared.fallible.iter!
  loop
    Some k = it.next! else break
    | k.1 == 0 or found.iter!.any (f -> f.0 == k.0) or asynchronous.contains (&k.0) = ()
    | _                                                                             = found.push (k.0.clone!, k.1 == 1)
  it = (crate.dependency.imported_paths program).into_iter!
  loop
    Some pair = it.next! else break
    segs : Vec (&str) = (pair.0.split "::").collect!
    | segs.len! < 2 or found.iter!.any (f -> f.0 == pair.1) = ()
    | _                                                     =
      key = format "@{segs[0]}::{segs[segs.len! - 1]}"
      | declared.fallible.iter!.find (k -> k.0 == key and k.1 != 0) is Some held = found.push (pair.1.clone!, held.1 == 1)
  found

methods_with : &Declarations -> Vec (String, u8)
methods_with declared =
  found = methods_in declared
  it = declared.fallible.iter!
  loop
    Some k = it.next! else break
    | not k.0.contains "::" or k.0.starts_with "@" = ()
    | (k.0.rsplit "::").next! is Some name         =
      | found.iter!.position (f -> f.0 == name) is Some at =
        | found[at].1 != k.1 =
          found[at].1 = 3
      | _                                                  = found.push (name.to_string!, k.1)
  found

known_in : &Program -> Vec (String, bool)
known_in program =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f and not f.sig.is_async =
      | &f.sig.ret is Some ret =
        text = ret.text.trim!
        | text.starts_with "Result<" = found.push (f.name.text.clone!, true)
        | text.starts_with "Option<" = found.push (f.name.text.clone!, false)
      | unsigned_item item     =
        shape = fn_shape f
        | shape == 1 = found.push (f.name.text.clone!, true)
        | shape == 2 = found.push (f.name.text.clone!, false)
    | _                                        = ()
  found

async_names : &Program -> Vec String
async_names program = (program.items.iter!.filter_map (item ->
  | item is Item.Fn f and f.sig.is_async = Some f.name.text.clone!
  | _                                    = None)).collect!

rows_of : &[(String, bool)] -> Vec (String, Row)
rows_of known =
  found = Vec.new!
  it = known.iter!
  loop
    Some k = it.next! else break
    row =
      | k.1 = Row.single $ Effect.Fails $ Ty.named "_"
      | _   = Row.single Effect.Absent
    found.push (k.0.clone!, row)
  found

note : &Plan -> Span -> Code -> String -> ()
note plan span code text = plan.found.borrow_mut!.push (span, code, text)
```

`discharge_site` rewrites one expression. A reified operand is left as the value it is,
`.must` becomes `.unwrap ()`, and `else` goes to `lower_else`.

```voltaic
pub(crate) discharge_site : &mut Expr -> &Plan -> ()
discharge_site e plan =
  at = e.span!
  | e is Expr.Unary { op, operand, .. } and *op == UnaryOp.Reify   =
    held = std.mem.replace operand.as_mut! (Expr.Unit span: at)
    *e = held
    ()
  | e is Expr.Field { recv, name, .. } and name.text == "must"     =
    held = std.mem.replace recv.as_mut! (Expr.Unit span: at)
    *e = Expr.Dot
      recv: Box.new held
      name: Ident text: "unwrap".to_string! span: at
      args: Vec.new!
      span: at
    ()
  | e is Expr.Binary { op, lhs, rhs, .. } and *op == BinaryOp.Else = lower_else e plan
  | _                                                              = ()
```

`lower_else` picks the lowering of `a else b`. It reads what `a` can do, fail or be
absent, from its shape or from Lattice, and refuses an `else` with nothing to discharge,
with more than one layer to discharge, or with a handler where there is no error to
name. Lattice's `Discharge` then chooses the lowering. A fallback passed to `unwrap_or`
is passed by value only when it is `cheap`, meaning a literal or a name; any other goes
to `unwrap_or_else` in a closure, so it runs only when taken.

```voltaic
cheap : &Expr -> bool
cheap e =
  | e is Expr.Num { .. } or Expr.Quantity { .. } or Expr.Bool { .. } or Expr.Char { .. }              = true
  | e is Expr.StrLit { .. } or Expr.RawLit { .. } or Expr.Unit { .. }                                 = true
  | e is Expr.Ident _ or Expr.Path { .. }                                                             = true
  | e is Expr.Paren { inner, .. }                                                                     = cheap inner
  | e is Expr.Unary { op, operand, .. } and *op == UnaryOp.Neg and operand.as_ref! is Expr.Num { .. } = true
  | _                                                                                                 = false

lower_else : &mut Expr -> &Plan -> ()
lower_else e plan = 'done
  at = e.span!
  Expr.Binary {
    lhs,
    rhs,
    ..
  } = e else break 'done ()
  handler =
    | rhs.as_ref! is Expr.Lambda { params, .. } = params.len! == 1
    | _                                         = false
  known = rows_of $ plan.known.as_slice!
  shape = method_shape plan $ lhs.as_ref!
  typed = (plan.typed.get $ &lhs.span!).copied!.filter (s -> *s != 0)
  | shape == Some 3 and typed.is_none! =
    note plan at Code.ValueUnknown $ "this method call has no type Lattice knows, so `else` cannot tell whether it fails or is absent".to_string!
    ()
  | _                                  =
    form =
      | handler = Discharge.Handler
      | _       = Discharge.Fallback
    read =
      | shape == Some 1 = Row.single $ Effect.Fails $ Ty.named "_"
      | shape == Some 2 = Row.single Effect.Absent
      | shape == Some 3 = Row.empty!
      | _               = voltaic_lattice.expr_row_with lhs.as_ref! known.as_slice!
    silent = not read.effects!.iter!.any (f -> f.is_fallible!)
    subject =
      | silent and typed == Some 1 = Row.single $ Effect.Fails $ Ty.named "_"
      | silent and typed == Some 2 = Row.single Effect.Absent
      | _                          = read
    spoken = voltaic_lattice.escape_row_with rhs.as_ref! known.as_slice!
    fallback =
      | rhs.as_ref! is Expr.Return { .. } = spoken.join (&Row.single Effect.Diverges)
      | _                                 = spoken
    layers = (subject.effects!.iter!.filter (f -> form.removes f)).count!
    fails  = subject.effects!.iter!.any (f -> f.error_type!.is_some!)
    absent = subject.effects!.iter!.any (f -> f.is_fallible! and f.error_type!.is_none!)
    | layers == 0 and handler and absent =
      note plan at Code.HandlerWithoutError $ "this value can be absent but cannot fail, so there is no error for `else` to name".to_string!
      ()
    | layers == 0                        =
      note plan at Code.NothingToDischarge $ "this `else` has nothing to discharge: the value on its left is not known to fail or to be absent".to_string!
      ()
    | layers > 1                         =
      note plan at Code.TwoLayers $ "this value can fail in more than one way, and one `else` discharges one layer".to_string!
      ()
    | _                                  =
      | form.lowering (&subject) (&fallback) is Some chosen =
        picked =
          | chosen == Lowering.UnwrapOr and not cheap rhs.as_ref! = Lowering.UnwrapOrElse
          | _                                                     = chosen
        held = std.mem.replace lhs.as_mut! (Expr.Unit {
          span = at,
        })
        spare = std.mem.replace rhs.as_mut! (Expr.Unit {
          span = at,
        })
        *e =
          | picked is Lowering.UnwrapOr     = Expr.Dot {
            recv = Box.new held,
            name = Ident {
              text = "unwrap_or".to_string!,
              span = at,
            },
            args = vec spare,
            span = at,
          }
          | picked is Lowering.UnwrapOrElse =
            closure =
              | handler = spare
              | fails   = Expr.Lambda {
                params = vec (Param {
                  name = Ident {
                    text = "_".to_string!,
                    span = at,
                  },
                  ty = None,
                  span = at,
                }),
                body = Box.new spare,
                is_move = false,
                span = at,
              }
              | _       = Expr.Lambda {
                params = Vec.new!,
                body = Box.new spare,
                is_move = false,
                span = at,
              }
            Expr.Dot {
              recv = Box.new held,
              name = Ident {
                text = "unwrap_or_else".to_string!,
                span = at,
              },
              args = vec closure,
              span = at,
            }
          | _                               =
            joint =
              | fails = BinaryOp.Catch
              | _     = BinaryOp.Coalesce
            Expr.Binary {
              op = joint,
              lhs = Box.new held,
              rhs = Box.new spare,
              span = at,
            }
        ()
      | _                                                   = ()
      ()
    ()
```

`Propagation` is the propagating walk's state. `seen` collects the fallible calls met
and `covered` the ones something already handles; `lift` lists the spans that are to
receive a `?`. `slots` gives, for each function of the file, the shape each parameter's
written type admits, so a call passed where a `Result` or `Option` is expected keeps its
value ([doc 140 §7.1](<../../../docs/140 - 141 - What Is Implicit.md#71-the-40-spelling-q12>)).

```voltaic
@derive Debug PartialEq Eq
pub data Propagation
  pub known      (Vec (String, bool))
  pub methods    (Vec (String, u8))
  pub slots      (Vec (String, Vec u8))
  pub by_default bool
  pub strict     bool
  pub lift       (Vec Span)
  pub admits     (std.cell.Cell u8)
  pub report     bool
  pub seen       (RefCell (Vec Span))
  pub covered    (RefCell (Vec Span))
  pub tries      (RefCell (Vec Span))
  pub doubtful   (RefCell (Vec Span))
  pub bound      (RefCell (Vec (String, Span, Span)))
  pub found      (RefCell (Vec (Span, Code, String)))
```

`propagate` works in two walks when the module opted in. The first, over a copy, finds
the fallible calls nothing handles. The second, over the program, adds `?` to them.

```voltaic
pub(crate) propagate : &mut Program -> &Declarations -> Vec Unresolved
propagate program declared =
  known           = known_with program declared
  methods         = methods_with declared
  slots           = slots_in program
  by_default      = opted_in program
  lift : Vec Span = Vec.new!
  | by_default =
    copy = program.clone!
    survey = Propagation
      known: known.clone!
      methods: methods.clone!
      slots: slots.clone!
      by_default: by_default
      strict: true
      lift: Vec.new!
      admits: std.cell.Cell.new 0
      report: true
      seen: RefCell.new $ Vec.new!
      covered: RefCell.new $ Vec.new!
      tries: RefCell.new $ Vec.new!
      doubtful: RefCell.new $ Vec.new!
      bound: RefCell.new $ Vec.new!
      found: RefCell.new $ Vec.new!
    walk_fns (&mut copy) $ survey
    held = survey.covered.borrow!
    lift = (survey.seen.borrow!.iter!.filter (s -> not held.contains s)).copied!.collect!
  plan = Propagation
    known: known
    methods: methods
    slots: slots
    by_default: by_default
    strict: false
    lift: lift
    admits: std.cell.Cell.new 0
    report: false
    seen: RefCell.new $ Vec.new!
    covered: RefCell.new $ Vec.new!
    tries: RefCell.new $ Vec.new!
    doubtful: RefCell.new $ Vec.new!
    bound: RefCell.new $ Vec.new!
    found: RefCell.new $ Vec.new!
  walk_fns program $ plan
  open : Vec Unresolved = (plan.found.into_inner!.into_iter!.map (w -> refusal w.0 w.1 w.2)).collect!
  open.sort_by_key (u -> u.span)
  open
```

`walk_fns` visits each function with the shape its return type admits, and
`cover_tails` marks a function's tail expressions as covered, since a fallible tail is
the function's result, and those of each local function its `where` defines
(`cover_local_tails`, #763). A tail that only names the binding just above it,
`r = parse text` then `r`, returns that call's value, so the call is covered too
(`cover_returned_binding`, #765); not under 3.x's reading, where such a binding
propagated and the migrator keeps the `~` that says it does not.

```voltaic
walk_fns : &mut Program -> &Propagation -> ()
walk_fns program plan =
  it = program.items.iter_mut!
  loop
    Some item = it.next! else break
    | item is Item.Fn f           =
      plan.admits.set $ fn_shape f
      cover_tails f plan
      crate.visit.rewrite_fn f (Pass.Propagate plan)
    | item is Item.Instance block =
      members = block.members.iter_mut!
      loop
        Some member = members.next! else break
        | member is ClassMember.Method f =
          plan.admits.set $ fn_shape f
          cover_tails f plan
          crate.visit.rewrite_fn f (Pass.Propagate plan)
    | _                           = ()

cover_tails : &FnDecl -> &Propagation -> ()
cover_tails f plan =
  it = f.clauses.iter!
  loop
    Some clause = it.next! else break
    | &clause.body is ClauseBody.Plain block  = cover_tail_block block plan
    | &clause.body is ClauseBody.Guarded rows = cover_tail_rows rows plan
    cover_local_tails clause.wheres.as_slice! plan

cover_local_tails : &[Stmt] -> &Propagation -> ()
cover_local_tails stmts plan =
  it = stmts.iter!
  loop
    Some stmt = it.next! else break
    | &stmt.expr is Expr.Item { item, .. } and item.as_ref! is Item.Fn decl = cover_tails decl plan

cover_tail_rows : &[Guard] -> &Propagation -> ()
cover_tail_rows rows plan =
  it = rows.iter!
  loop
    Some row = it.next! else break
    cover_tail_block (&row.body) plan

cover_tail_block : &Block -> &Propagation -> ()
cover_tail_block block plan =
  | block.stmts.last! is Some last =
    cover_tail (&last.expr) plan
    cover_returned_binding block.stmts.as_slice! plan
  | _                              = ()

cover_returned_binding : &[Stmt] -> &Propagation -> ()
cover_returned_binding stmts plan = 'done
  | stmts.len! < 2 or not plan.strict or voltaic_lattice.legacy_reading! = break 'done ()
  Expr.Ident n = bare $ &stmts[stmts.len! - 1].expr else break 'done ()
  Expr.Binding b = &stmts[stmts.len! - 2].expr else break 'done ()
  Pattern.Binding name = &b.pattern else break 'done ()
  | b.ty.is_none! and name.text == n.text and fallible_here (bare $ &b.value) plan = plan.covered.borrow_mut!.push $ (bare $ &b.value).span!

cover_tail : &Expr -> &Propagation -> ()
cover_tail e plan =
  tail = bare e
  | tail is Expr.If { then_block, r#otherwise, .. } =
    cover_tail_block then_block plan
    | r#otherwise is Some block = cover_tail_block block plan
    ()
  | tail is Expr.Block { body, .. }                 = cover_tail_block body plan
  | tail is Expr.Ladder { rows, .. }                = cover_tail_rows rows plan
  | tail is Expr.Case { arms, .. }                  =
    it = arms.iter!
    loop
      Some arm = it.next! else break
      cover_tail (&arm.body) plan
    ()
  | plan.strict and fallible_here tail plan         = plan.covered.borrow_mut!.push $ tail.span!
```

`opted_in` is true for every module, since errors propagate by default
([doc 140 §7.1](<../../../docs/140 - 141 - What Is Implicit.md#71-the-40-spelling-q12>)),
except a copy `unarmed` made and, under 3.x's reading, a module without
`@!voltaic::propagate`: [Lattice's `propagates`](../../voltaic-lattice/vlt/prelude.vlt.md)
answers for both. `unsigned_free` is true when the module has a free function with no
written return type, the one place an inferred error union can arise, and `unarmed` is a copy of the program marked as already propagated, for
[`annotate`](annotate.vlt.md)'s second walk once the `?` are written: the mark is
`voltaic_lattice.PROPAGATED`, the text of a blank-lines trivia, which no source can spell.

```voltaic
pub(crate) opted_in : &Program -> bool
opted_in program = voltaic_lattice.propagates program

pub(crate) unsigned_free : &Program -> bool
unsigned_free program = program.items.iter!.any unsigned_item

unsigned_item : &Item -> bool
unsigned_item (Item.Fn f) = f.sig.ret.is_none! and not f.member and f.name.text != "main"
unsigned_item _           = false

pub(crate) unarmed : &Program -> Program
unarmed program = 'done
  mut copy = program.clone!
  Some first = copy.items.first_mut! else break 'done copy
  (crate.lowering.leading_mut first).push $ voltaic_ast.Trivia
    kind: voltaic_ast.TriviaKind.BlankLines
    text: voltaic_lattice.PROPAGATED.to_string!
    span: (0, 0)
  copy

fn_shape : &FnDecl -> u8
fn_shape f =
  | &f.sig.ret is Some ret = written_shape ret
  | f.member               = 0
  | _                      = (f.clauses.iter!.map clause_shape).max!.unwrap_or 0

clause_shape : &Clause -> u8
clause_shape clause =
  | &clause.body is ClauseBody.Plain block = block.stmts.last!.map_or 0 (s -> built_shape $ bare $ &s.expr)
  | _                                      = 0

built_shape : &Expr -> u8
built_shape e =
  | e is Expr.Call { callee, .. } and callee.as_ref! is Expr.Ident n =
    | n.text == "Ok" or n.text == "Err" = 1
    | n.text == "Some"                  = 2
    | _                                 = 0
  | _                                                                = 0

written_shape : &TypeExpr -> u8
written_shape ty =
  text = ty.text.trim!
  | text.starts_with "Result<" = 1
  | text.starts_with "Option<" = 2
  | _                          = 0

slots_in : &Program -> Vec (String, Vec u8)
slots_in program =
  found : Vec (String, Vec u8) = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f =
      shapes : Vec u8 = (f.sig.params.iter!.map (p -> p.ty.as_ref!.map_or 0 written_shape)).collect!
      | shapes.iter!.any (s -> *s != 0) = found.push (f.name.text.clone!, shapes)
  found

slotted : &Propagation -> &Expr -> usize -> Vec usize
slotted plan call count =
  | callee_name call is Some name =
    | plan.slots.iter!.find (s -> s.0 == name) is Some held = ((0..count).filter (i -> (held.1.get (*i)).is_some_and (s -> *s != 0))).collect!
    | _                                                     = Vec.new!
  | _                             = Vec.new!

callee_name : &Expr -> Option String
callee_name e =
  | e is Expr.Call { callee, .. } =
    | callee.as_ref! is Expr.Ident n = Some $ n.text.clone!
    | _                              = None
  | _                             = None
```

The hooks for [`visit`](visit.vlt.md). `rewrite_site` adds the `?`, and `skips` names
the expressions the walk does not descend into.

```voltaic
pub(crate) propagate_site : &mut Expr -> &Propagation -> ()
propagate_site e plan =
  | plan.report =
    report_site e plan
    ()
  | _           =
    rewrite_site e plan
    ()

rewrite_site : &mut Expr -> &Propagation -> ()
rewrite_site e plan =
  | plan.by_default and plan.lift.contains (&e.span!) and is_call_form e =
    at   = e.span!
    held = std.mem.replace e (Expr.Unit span: at)
    *e = Expr.Try
      inner: Box.new held
      span: at
    ()
  | e is Expr.Binary { op, lhs, rhs, .. } and is_arith op                =
    lift lhs.as_mut! plan
    lift rhs.as_mut! plan
  | e is Expr.Unary { op, operand, .. } and *op == UnaryOp.Neg           = lift operand.as_mut! plan
  | e is Expr.Field { recv, name, .. } and name.text != "must"           = lift recv.as_mut! plan
  | _                                                                    = ()

lift : &mut Expr -> &Propagation -> ()
lift operand plan =
  at = operand.span!
  | callee_name operand is Some name =
    | plan.known.iter!.position (k -> k.0 == name) is Some hit =
      want =
        | plan.known[hit].1 = 1
        | _                 = 2
      | plan.admits.get! != want =
        note_not_admitted plan at
        ()
      | _                        =
        held = std.mem.replace operand (Expr.Unit span: at)
        *operand = Expr.Try
          inner: Box.new held
          span: at
        ()
      ()
    | _                                                        = ()
    ()
  | _                                = ()

note_not_admitted : &Propagation -> Span -> ()
note_not_admitted plan span = plan.found.borrow_mut!.push (span, Code.EffectNotAdmitted, "this call can fail or be absent, and the function around it does not return a `Result` or `Option` that can carry that".to_string!)

pub(crate) skips : &Expr -> Pass -> bool
skips e step =
  | step is Pass.Verifiable _                                                                      = crate.verifiable.is_boundary e
  | step is Pass.Propagate _ and e is Expr.Lambda { .. }                                           = true
  | step is Pass.Colour _ and e is Expr.Do { .. }                                                  = true
  | step is Pass.Exits _ and e is Expr.Lambda { .. } or Expr.AsyncBlock { .. } or Expr.Item { .. } = true
  | _                                                                                              = false
```

`propagation_edits` is the same survey for the migrator: the offsets where a `?` would
be implied, and the offsets of written `?` that can be dropped. `surveyed` runs it.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Edits
  pub marks (Vec (usize, usize))
  pub drops (Vec (usize, usize))

pub propagation_edits : &Program -> &Path -> Edits
propagation_edits program from =
  plan = surveyed program from
  held = plan.covered.borrow!
  starts : Vec (usize, usize) = ((plan.seen.borrow!.iter!.filter (s -> not held.contains s)).map (s -> (s.0, s.1))).collect!
  starts.sort!
  drops : Vec (usize, usize) = (plan.tries.borrow!.iter!.map (s -> (s.0, s.1))).collect!
  drops.sort!
  Edits marks: starts drops: drops

surveyed : &Program -> &Path -> Propagation
surveyed program from =
  copy = program.clone!
  known_requirements = crate.resolve.upstream_requirements (&copy) from
  _ = crate.attach.attach (&mut copy) known_requirements.as_slice!
  mut found = voltaic_lattice.walk $ &copy
  published = crate.resolve.upstream (&copy) from
  found.known.members.extend published.members.clone!
  found.known.types.extend published.types.clone!
  found.known.fallible.extend published.fallible.clone!
  plan = Propagation
    known: known_with program $ &found.known
    methods: methods_with $ &found.known
    slots: slots_in program
    by_default: true
    strict: true
    lift: Vec.new!
    admits: std.cell.Cell.new 0
    report: true
    seen: RefCell.new $ Vec.new!
    covered: RefCell.new $ Vec.new!
    tries: RefCell.new $ Vec.new!
    doubtful: RefCell.new $ Vec.new!
    bound: RefCell.new $ Vec.new!
    found: RefCell.new $ Vec.new!
  walk_fns (&mut copy) $ plan
  plan
```

`ambiguous` finds the calls doc 140 §7.1's table calls ambiguous, in a file that propagates
by default: a propagated call whose value goes where either the `Result` or its payload
would fit. Two shapes are recognised: a call passed straight to a macro that is not a
printing macro, such as `assert_eq!`, and a fresh binding of a call whose every later use
is a `{x:?}` hole. 3.x propagated both silently; in the window each is the warning
`VLT0717`, which [`lint`](lint.vlt.md) reports, and the flip makes it an error. A use is
read from the source text after the binding, to the end of its function. The survey runs
over a fresh parse of the source, since the program `lint` is handed has already had its
`?` written, and [`macro_names`](macro_names.vlt.md) runs over that parse first, so that a
macro called like a function, `assert_eq (parse a) 1`, is the macro call it lowers to
(#795).

```voltaic
FORMAT_MACROS : &[&str]
FORMAT_MACROS = &["print", "println", "eprint", "eprintln", "format", "write", "writeln", "panic"]

pub(crate) AMBIGUOUS_MESSAGE : &str
AMBIGUOUS_MESSAGE = "this call can fail, and its value goes where either the `Result` or its payload would fit"

pub(crate) AMBIGUOUS_HELP : &str
AMBIGUOUS_HELP = "write `~` before the call to keep the `Result`, or give the payload's type; 3.x propagates it, and from 4.0 this is an error"

pub ambiguous : &Program -> &Path -> &str -> Vec Span
ambiguous program from source =
  | not opted_in program or not (source.contains ":?}" or source.contains ":#?}" or source.contains "assert" or source.contains "dbg") = Vec.new!
  | _                                                                                                                                  =
    | voltaic_parser.parse_source source is Ok parsed =
      mut fresh = parsed
      _ = crate.macro_names.recognise_macros_at (&mut fresh) from
      plan = surveyed (&fresh) from
      held = plan.covered.borrow!
      lifted : Vec Span = (plan.seen.borrow!.iter!.filter (s -> not held.contains s)).copied!.collect!
      found : Vec Span = (plan.doubtful.borrow!.iter!.filter (s -> lifted.contains s)).copied!.collect!
      it = plan.bound.borrow!.clone!.into_iter!
      loop
        Some entry = it.next! else break
        | not lifted.contains (&entry.1) = ()
        | _                              =
          end = enclosing_end (&fresh) entry.2
          | end > entry.2.1 and end <= source.len! and only_debugged (&source[entry.2.1..end]) entry.0.as_str! = found.push entry.1
      found.sort!
      found.dedup!
      found
    | _                                               = Vec.new!

enclosing_end : &Program -> Span -> usize
enclosing_end program at = 'done
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f and f.span.0 <= at.0 and at.1 <= f.span.1 =
      break 'done f.span.1
  0

only_debugged : &str -> &str -> bool
only_debugged text name =
  uses     = 0
  debugged = 0
  bytes    = text.as_bytes!
  at       = 0
  loop
    Some offset = (text.get (at..text.len!)).and_then (rest -> rest.find name) else break
    start  = at + offset
    end    = start + name.len!
    at     = end
    before = start == 0 or not word_byte bytes[start - 1]
    after  = end >= bytes.len! or not word_byte bytes[end]
    | not (before and after) = ()
    | _                      =
      uses += 1
      | start > 0 and bytes[start - 1] == b'{' and (text.get (end..text.len!)).is_some_and (rest -> rest.starts_with ":?}" or rest.starts_with ":#?}") =
        debugged += 1
  uses > 0 and uses == debugged

word_byte : u8 -> bool
word_byte b = b.is_ascii_alphanumeric! or b == b'_'
```

What makes an expression fallible at a site: the shape of its callee by path or by
method, a field read, an arithmetic operand. `report_site` refuses a fallible call in a
function whose return type admits no failure. The callee of a call is never a site of its
own: `f a $ b` applies `f a` to `b`, so only the whole call can fail. Nor is an awaited
call: its value is a future, and only what it resolves to can fail.

```voltaic
bare : &Expr -> &Expr
bare e =
  | e is Expr.Paren { inner, .. } = bare $ inner.as_ref!
  | _                             = e

method_want : &Propagation -> &str -> u8
method_want plan name =
  | plan.methods.iter!.find (f -> f.0 == name) is Some held =
    | STD_FAILS.contains (&name) and held.1 != 1 or STD_ABSENT.contains (&name) and held.1 != 2 = 0
    | held.1 == 1 or held.1 == 2                                                                = held.1
    | _                                                                                         = 0
  | STD_FAILS.contains (&name)                              = 1
  | STD_ABSENT.contains (&name)                             = 2
  | CHAIN_RESULT.contains (&name)                           = 1
  | CHAIN_OPTION.contains (&name)                           = 2
  | _                                                       = 0

pub(crate) cover_source : &Expr -> Pass -> ()
cover_source e step =
  | step is Pass.Propagate plan and plan.strict and fallible_here (bare e) plan = plan.covered.borrow_mut!.push $ (bare e).span!

is_arith : &BinaryOp -> bool
is_arith op = *op == BinaryOp.Add or *op == BinaryOp.Sub or *op == BinaryOp.Mul or *op == BinaryOp.Div or *op == BinaryOp.Rem

reifies : &UnaryOp -> &Propagation -> bool
reifies op plan = *op == UnaryOp.Reify or *op == UnaryOp.Neg and not plan.strict

reads_field : &Propagation -> &str -> bool
reads_field plan name = not plan.strict or name == "must"

fallible_here : &Expr -> &Propagation -> bool
fallible_here e plan =
  | plan.by_default and e is Expr.Dot { name, args, .. }                                                        =
    | name.text == "expect" and args.len! == 1 = false
    | _                                        =
      want = method_want plan $ name.text.as_str!
      want != 0 and plan.admits.get! == want
  | e is Expr.Call { callee, .. } and callee.as_ref! is Expr.Path { text, .. } and text.starts_with "std::fs::" = plan.admits.get! == 1
  | e is Expr.Call { callee, .. } and callee.as_ref! is Expr.Path { text, .. }                                  =
    want = path_want plan $ text.as_str!
    want != 0 and plan.admits.get! == want
  | _                                                                                                           =
    | callee_name e is Some name =
      | plan.known.iter!.position (k -> k.0 == name) is Some hit =
        want =
          | plan.known[hit].1 = 1
          | _                 = 2
        plan.admits.get! == want
      | _                                                        = false
    | _                          = false

path_want : &Propagation -> &str -> u8
path_want plan text = 'done
  | plan.known.iter!.position (k -> k.0 == text) is Some at =
    | plan.known[at].1 = 1
    | _                = 2
  | _                                                       =
    segs : Vec (&str) = (text.split "::").collect!
    | segs.len! < 2 = 0
    | _             =
      head =
        | segs[0] == "super" = "crate"
        | _                  = segs[0]
      last = segs[segs.len! - 1]
      owner = segs[segs.len! - 2]
      keys : Vec String = Vec.new!
      keys.push $ format "@{text}"
      | head == "crate" and segs.len! >= 3 = keys.push $ format "@crate::{owner}::{last}"
      keys.push $ format "@{head}::{last}"
      it = keys.iter!
      loop
        Some key = it.next! else break
        | plan.known.iter!.position (k -> &k.0 == key) is Some at =
          | plan.known[at].1 =
            break 'done 1
          break 'done 2
      0

report_site : &Expr -> &Propagation -> ()
report_site e plan =
  | fallible_here e plan = plan.seen.borrow_mut!.push $ e.span!
  held : Vec (&Expr) = Vec.new!
  | e is Expr.Try { inner, .. }                                                        =
    held.push $ bare $ inner.as_ref!
    | plan.report and plan.strict and fallible_here (bare $ inner.as_ref!) plan = plan.tries.borrow_mut!.push $ e.span!
  | e is Expr.Unary { op, operand, .. } and reifies op plan                            = held.push $ bare $ operand.as_ref!
  | e is Expr.Field { recv, name, .. } and reads_field plan name.text.as_str!          = held.push $ bare $ recv.as_ref!
  | e is Expr.Dot { recv, name, .. } and CARRIER_METHODS.contains (&name.text.as_str!) = held.push $ bare $ recv.as_ref!
  | e is Expr.Return { value, .. }                                                     = held.push $ bare $ value.as_deref!.unwrap_or e
  | plan.strict and e is Expr.Case { scrutinee, .. }                                   = held.push $ bare $ scrutinee.as_ref!
  | plan.strict and e is Expr.Draw { value, .. }                                       = held.push $ bare $ value.as_ref!
  | e is Expr.Await { value, .. }                                                      = held.push $ bare $ value.as_ref!
  | plan.strict and e is Expr.Is { inner, .. }                                         = held.push $ bare $ inner.as_ref!
  | e is Expr.Binding b and b.ty.as_ref!.is_some_and (t -> written_shape t != 0)       = held.push $ bare $ &b.value
  | plan.strict and e is Expr.Binding b and b.ty.is_none!                              =
    | &b.pattern is Pattern.Binding name and fallible_here (bare $ &b.value) plan = plan.bound.borrow_mut!.push (name.text.clone!, (bare $ &b.value).span!, b.span)
  | plan.strict and e is Expr.MacroCall { name, args, .. }                             =
    | not FORMAT_MACROS.contains (&name.as_str!) =
      it = args.iter!
      loop
        Some arg = it.next! else break
        | fallible_here (bare arg) plan = plan.doubtful.borrow_mut!.push $ (bare arg).span!
  | e is Expr.Call { callee, args, .. }                                                =
    held.push $ bare $ callee.as_ref!
    it = (slotted plan e $ args.len!).into_iter!
    loop
      Some at = it.next! else break
      held.push $ bare $ &args[at]
  | e is Expr.Binary { op, lhs, rhs, .. }                                              =
    | *op == BinaryOp.Else or *op == BinaryOp.Coalesce or *op == BinaryOp.Catch   = held.push $ bare $ lhs.as_ref!
    | *op == BinaryOp.Eq or *op == BinaryOp.Ne or not plan.strict and is_arith op =
      held.push $ bare $ lhs.as_ref!
      held.push $ bare $ rhs.as_ref!
    | _                                                                           = ()
  | _                                                                                  = ()
  it = held.into_iter!
  loop
    Some child = it.next! else break
    | fallible_here child plan = plan.covered.borrow_mut!.push $ child.span!

is_call_form : &Expr -> bool
is_call_form (Expr.Call { .. }) = true
is_call_form (Expr.Dot { .. }) = true
is_call_form _ = false
```
