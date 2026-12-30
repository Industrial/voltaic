# Parameters that become borrows

A private function with no written signature may take a parameter by reference when
every use of the function is a full call. The signature is filled with `&T`, and each
call site then has to pass `&x`. This module decides which functions are eligible and
rewrites the sites; [doc 94, Mode Inference](<../../../docs/94 - 96 - Mode Inference.md>) describes the modes it reads.

`Counts` tallies, per candidate, how many times its name is mentioned and how many of
those are saturated calls. `Sites` holds, per function, which parameters became borrows,
the binders of the `let` bindings that become `mut` (#518, below), and the arguments a
callee's parameter type borrows, `true` for `&mut` (#514, below); `bound` collects each
binding of a plain name as it passes, with its binder, its value and whether it is written
`mut`, for the migrator. `moving` holds the closures that become `move` (#519, in
[`capture`](capture.vlt.md)), and `owned` collects each name written `x@owned`, which is
what forces one; `closures` collects every closure.

```voltaic
import voltaic_ast.Span
import voltaic_lattice.Ty

@derive Debug PartialEq Eq
pub data Counts
  names   (Vec String)
  arities (Vec usize)
  found   (RefCell (Vec (usize, usize)))

@derive Debug PartialEq Eq
pub data Sites
  rows     (Vec (String, Vec bool))
  held     (RefCell (Vec String))
  mutable  (Vec Span)
  lent     (RefCell (Vec (Span, bool)))
  bound    (RefCell (Vec (Span, Span, Span, bool)))
  moving   (Vec Span)
  owned    (RefCell (Vec (String, Span)))
  closures (RefCell (Vec Expr))
```

A candidate is a private top-level function with parameters and no written return type.
`eligible` returns the spans of the candidates whose mentions are all saturated calls.

```voltaic
candidates : &Program -> Vec (String, usize, Span)
candidates program =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f and f.owner.is_none! and f.sig.ret.is_none! and f.visibility == Visibility.Private and not f.sig.params.is_empty! and f.sig.params.iter!.all (p -> p.ty.is_none! and (Mode.of_receiver $ &p.name.text).is_none!) = found.push (f.name.text.clone!, f.sig.params.len!, f.span)
  found

pub(crate) eligible : &mut Program -> Vec Span
eligible program =
  named = candidates program
  zeros : Vec (usize, usize) = (named.iter!.map (_ -> (0, 0))).collect!
  counts = Counts
    names: (named.iter!.map (c -> c.0.clone!)).collect!
    arities: (named.iter!.map (c -> c.1)).collect!
    found: RefCell.new zeros
  crate.visit.rewrite_program program (Pass.Tally $ &counts)
  tallies = counts.found.into_inner!
  spans   = Vec.new!
  it = named.iter!.zip tallies.iter!
  loop
    Some pair = it.next! else break
    | pair.1.0 == pair.1.1 = spans.push pair.0.2
  spans
```

The tallying hooks for [`visit`](visit.vlt.md).

```voltaic
pub(crate) tally_site : &mut Expr -> &Counts -> ()
tally_site e counts =
  tally_mention e counts
  tally_call e counts

tally_mention : &mut Expr -> &Counts -> ()
tally_mention e counts =
  | e is Expr.Ident id and counts.names.iter!.position (n -> n == &id.text) is Some at =
    counts.found.borrow_mut![at].0 += 1

tally_call : &mut Expr -> &Counts -> ()
tally_call e counts =
  | e is Expr.Call { callee, args, .. } and callee.as_ref! is Expr.Ident id and counts.names.iter!.position (n -> n == &id.text) is Some at and counts.arities[at] == args.len! =
    counts.found.borrow_mut![at].1 += 1
```

`owned_types` lists the program's data types that are not `Copy`, and `borrowable` says
whether a type's text is one of those or a standard owned collection. `mode_of` looks up
a binder's inferred mode.

```voltaic
pub(crate) owned_types : &Program -> Vec String
owned_types program =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Data d and not d.is_union and not voltaic_emit.is_copy d = found.push d.name.text.clone!
  found

pub(crate) borrowable : &str -> &[String] -> bool
borrowable text owned =
  shown = text.trim!
  | shown.contains '&' or shown.contains '(' or shown.contains "->" or shown.contains "impl" or shown.contains "dyn" or shown.contains '\'' = false
  | _                                                                                                                                       =
    head = (shown.split '<').next!.unwrap_or ""
    head == "String" or head == "Vec" or head == "HashMap" or head == "HashSet" or head == "BTreeMap" or head == "BTreeSet" or head == "VecDeque" or head == "PathBuf" or owned.iter!.any (n -> n == head)

pub(crate) mode_of : &[(String, Mode)] -> &str -> Mode
mode_of modes binder = 'done
  it = modes.iter!
  loop
    Some row = it.next! else break
    | row.0 == binder =
      break 'done row.1
  Mode.Owned
```

`apply` rewrites the call sites. An argument that is already a borrow, or a name the
enclosing function itself holds by reference, is passed as it is.

```voltaic
pub(crate) apply : &mut Program -> Vec (String, Vec bool) -> ()
apply program rows =
  | rows.is_empty! = ()
  | _              =
    sites = Sites
      rows: rows
      held: RefCell.new $ Vec.new!
      mutable: Vec.new!
      lent: RefCell.new $ Vec.new!
      bound: RefCell.new $ Vec.new!
      moving: Vec.new!
      owned: RefCell.new $ Vec.new!
      closures: RefCell.new $ Vec.new!
    it = program.items.iter_mut!
    loop
      Some item = it.next! else break
      *sites.held.borrow_mut! = held_of item $ &sites.rows
      crate.visit.rewrite_item item (Pass.Borrow $ &sites)
    ()

held_of : &Item -> &[(String, Vec bool)] -> Vec String
held_of item rows =
  held = Vec.new!
  | item is Item.Fn f and rows.iter!.find (row -> row.0 == f.name.text) is Some row =
    it = f.sig.params.iter!.zip row.1.iter!
    loop
      Some pair = it.next! else break
      | *pair.1 = held.push pair.0.name.text.clone!
  held

is_held : &Expr -> &Sites -> bool
is_held (Expr.Ident id) sites = sites.held.borrow!.contains (&id.text)
is_held _ _ = false

is_borrow : &Expr -> bool
is_borrow e =
  | e is Expr.Unary { op, .. } = *op == UnaryOp.Ref
  | _                          = false
```

Inside a function whose parameter became a borrow, a comparison against that parameter
needs a dereference. `deref_in` adds it.

```voltaic
pub(crate) deref_in : &mut FnDecl -> &[String] -> ()
deref_in f names =
  | names.is_empty! = ()
  | _               =
    crate.visit.rewrite_fn f (Pass.Derefs names)
    ()

is_comparison : &BinaryOp -> bool
is_comparison op = *op == BinaryOp.Eq or *op == BinaryOp.Ne or *op == BinaryOp.Lt or *op == BinaryOp.Gt or *op == BinaryOp.Le or *op == BinaryOp.Ge

pub(crate) deref_site : &mut Expr -> &[String] -> ()
deref_site e names =
  | e is Expr.Binary { op, lhs, rhs, .. } and is_comparison op =
    deref_operand lhs.as_mut! names
    deref_operand rhs.as_mut! names

deref_operand : &mut Expr -> &[String] -> ()
deref_operand operand names =
  | operand is Expr.Ident id and names.contains (&id.text) =
    at   = operand.span!
    held = std.mem.replace operand (Expr.Unit span: at)
    *operand = Expr.Unary
      op: UnaryOp.Deref
      operand: Box.new held
      span: at
```

`borrow_site` is the hook that adds `&` to an argument, records each binding in `bound`
except one it is about to make `mut`, marks `mut` a binding whose binder is in `mutable`,
and borrows an argument in `lent`, once: the entry is taken when it is used, so a wrapper
with the argument's own span is not borrowed again. It also makes a closure in `moving` `move`, and
records in `owned` each name written `x@owned`.

```voltaic
pub(crate) borrow_site : &mut Expr -> &Sites -> ()
borrow_site e sites =
  at    = e.span!
  taken = sites.lent.borrow!.iter!.position (l -> l.0 == at)
  | taken is Some index =
    removed = sites.lent.borrow_mut!.remove index
    held    = std.mem.replace e (Expr.Unit span: at)
    op =
      | removed.1 = UnaryOp.RefMut
      | _         = UnaryOp.Ref
    *e = Expr.Unary
      op: op
      operand: Box.new held
      span: at
    ()
  | _                   =
    | e is Expr.Lambda { is_move, span, .. } and not *is_move and sites.moving.contains span                                                                              =
      *is_move = true
    | e is Expr.ModeAscribe { inner, mode, .. } and mode.text == "owned" and inner.as_ref! is Expr.Ident id                                                               = sites.owned.borrow_mut!.push (id.text.clone!, id.span)
    | e is Expr.Lambda { .. }                                                                                                                                             = sites.closures.borrow_mut!.push e.clone!
    | e is Expr.Binding b and &b.pattern is Pattern.Binding name and (b.is_mut or not sites.mutable.contains (&name.span))                                                = sites.bound.borrow_mut!.push (b.span, name.span, b.value.span!, b.is_mut)
    | e is Expr.Binding b and not b.is_mut and &b.pattern is Pattern.Binding name and sites.mutable.contains (&name.span)                                                 =
      b.is_mut = true
    | e is Expr.Binding b and not (&b.pattern is Pattern.Binding _)                                                                                                       = mark_pattern (&mut b.pattern) $ sites.mutable.as_slice!
    | e is Expr.Case { arms, .. }                                                                                                                                         =
      it = arms.iter_mut!
      loop
        Some arm = it.next! else break
        mark_pattern (&mut arm.pattern) $ sites.mutable.as_slice!
    | e is Expr.If { condition, .. }                                                                                                                                      =
      it = condition.operands.iter_mut!
      loop
        Some operand = it.next! else break
        | operand is voltaic_ast.ConditionOperand.Pattern { pattern, .. } = mark_pattern pattern $ sites.mutable.as_slice!
    | e is Expr.For { binder, .. } and sites.mutable.contains (&binder.span) and not binder.text.starts_with "mut "                                                       =
      binder.text = format "mut {binder.text}"
    | e is Expr.Call { callee, args, .. } and callee.as_ref! is Expr.Ident id and sites.rows.iter!.find (row -> row.0 == id.text) is Some row and row.1.len! == args.len! =
      it = args.iter_mut!.enumerate!
      loop
        Some pair = it.next! else break
        | row.1[pair.0] and not is_borrow pair.1 and not is_held pair.1 sites =
          at_inner = pair.1.span!
          held     = std.mem.replace pair.1 (Expr.Unit span: at_inner)
          *pair.1 = Expr.Unary
            op: UnaryOp.Ref
            operand: Box.new held
            span: at_inner
    | _                                                                                                                                                                   = ()
    ()
```

## Bindings that become `mut`

`mutable_bindings` is #518's inference
([doc 141 §4](<../../../docs/140 - 141 - What Is Implicit.md#4-518--mut-is-inferred-from-use>)):
the bindings with no written `mut` that a use mutates, by their binder's span: a `let`, a
parameter or a pattern binder, and a `let` holding a closure that is called (`called_closures`). Each
use Lattice lists ([`mutations_of`](../../voltaic-lattice/vlt/infer_mode.vlt.md)) is
resolved through the query layer to the binding it reaches, and kept when the binding
needs `mut` for it. Rebinding the name, taking `&mut` or `@unique` of it, and naming it in
a `rust` block always do. A write through a place rooted at it, or a call of a method that
takes `&mut self` on such a place, do only when the binding holds a value rather than a
reference. A use whose binding's type Lattice did not settle is left as it is, and
rustc's error names it, because a `mut` the binding does not need would be rustc's
`unused_mut`. A parameter or a pattern binder named only in a `rust` block is not made `mut`,
since a block that only reads it would leave that warning. `make_mutable` writes the result
into the program.

```voltaic
pub(crate) mutable_bindings : &Program -> &voltaic_lattice.Query -> Vec Span
mutable_bindings program query =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    each = (uses_in item).into_iter!
    loop
      Some used = each.next! else break
      | binding_reached (&used) query is Some at and not found.contains (&at) = found.push at
  called = (called_closures program query).into_iter!
  loop
    Some at = called.next! else break
    | not found.contains (&at) = found.push at
  found

pub(crate) make_mutable : &mut Program -> Vec Span -> ()
make_mutable program mutable =
  | mutable.is_empty! = ()
  | _                 =
    mutable_parameters program $ mutable.as_slice!
    sites = Sites
      rows: Vec.new!
      held: RefCell.new $ Vec.new!
      mutable: mutable
      lent: RefCell.new $ Vec.new!
      bound: RefCell.new $ Vec.new!
      moving: Vec.new!
      owned: RefCell.new $ Vec.new!
      closures: RefCell.new $ Vec.new!
    crate.visit.rewrite_program program (Pass.Borrow $ &sites)
    ()
```

`called_closures` is the sixth source of doc 141 §4.2 seen from the other side: a binding
whose value is a closure that mutates a capture holds an `FnMut`, and calling it needs the
binding `mut`. `mutates_capture` asks the first, by the test a binding's own uses get
(`mutates_outside`), and `calls_binder` whether a call's callee is
the binding; `bindings_of` lists the program's bindings of a plain name as `bound`
records them.

```voltaic
called_closures : &Program -> &voltaic_lattice.Query -> Vec Span
called_closures program query =
  closures = closures_of program
  calls    = calls_of program
  found    = Vec.new!
  it = (bindings_of program).into_iter!
  loop
    Some held = it.next! else break
    value = held.2
    | not held.3 and closures.iter!.any (c -> c.span!.0 <= value.0 + 1 and value.1 <= c.span!.1 + 1 and within c.span! value and mutates_capture c query) and calls.iter!.any (call -> calls_binder call held.1 query) = found.push held.1
  found

mutates_capture : &Expr -> &voltaic_lattice.Query -> bool
mutates_capture closure query =
  | closure is Expr.Lambda { body, span, .. } = (voltaic_lattice.mutations_in body).iter!.any (m -> mutates_outside m (*span) query)
  | _                                         = false

mutates_outside : &voltaic_lattice.Mutation -> Span -> &voltaic_lattice.Query -> bool
mutates_outside used closure query =
  | crate.capture.binder_at (&used.name) used.at.0 closure query is Some binder =
    | query.type_at binder.span.0 is Some typing = used.touch != voltaic_lattice.Touch.Named and needs_mut used (&typing.ty) query
    | _                                          = false
  | _                                                                           = false

calls_binder : &Expr -> Span -> &voltaic_lattice.Query -> bool
calls_binder call binder query =
  | call is Expr.Call { callee, .. } and callee.as_ref! is Expr.Ident id = (reached_by id query).is_some_and (l -> l.span == binder)
  | _                                                                    = false

bindings_of : &Program -> Vec (Span, Span, Span, bool)
bindings_of program =
  sites = Sites
    rows: Vec.new!
    held: RefCell.new $ Vec.new!
    mutable: Vec.new!
    lent: RefCell.new $ Vec.new!
    bound: RefCell.new $ Vec.new!
    moving: Vec.new!
    owned: RefCell.new $ Vec.new!
    closures: RefCell.new $ Vec.new!
  copy = program.clone!
  crate.visit.rewrite_program (&mut copy) (Pass.Borrow $ &sites)
  sites.bound.into_inner!
```

`mutable_parameters` writes the parameters and pattern binders among them that the
function's own items hold: a parameter of a function whose one equation binds plain names
is spelled `mut name` in the signature, which is how the emitter writes `mut name: T` (never
a receiver, whose mode is `&mut self` already, and only a parameter whose written type is a
value, not a reference: `owns`), and
a binder in any other equation's patterns is spelled `mut name` in the pattern
(`mark_pattern`), which the emitter writes as it is (`Some(mut v)`). The binders inside a
body's patterns are marked by `borrow_site`.

```voltaic
mutable_parameters : &mut Program -> &[Span] -> ()
mutable_parameters program mutable =
  it = program.items.iter_mut!
  loop
    Some item = it.next! else break
    | item is Item.Fn f           = mutable_in f mutable
    | item is Item.Instance block =
      each = block.members.iter_mut!
      loop
        Some member = each.next! else break
        | member is ClassMember.Method f = mutable_in f mutable
    | _                           = ()

mutable_in : &mut FnDecl -> &[Span] -> ()
mutable_in f mutable =
  simple = f.clauses.len! == 1 and f.clauses[0].patterns.iter!.all voltaic_ast.Pattern.is_irrefutable
  | simple =
    at = 0
    loop
      | at >= f.clauses[0].patterns.len! or at >= f.sig.params.len!                                                                                                                                                                                             =
        break
      | &f.clauses[0].patterns[at] is Pattern.Binding id and mutable.contains (&id.span) and not f.sig.params[at].name.text.starts_with "mut " and (Mode.of_receiver $ &f.sig.params[at].name.text).is_none! and id.text != "self" and owns (&f.sig.params[at]) =
        f.sig.params[at].name.text = format "mut {(f.sig.params[at].name.text)}"
      at += 1
    ()
  | _      =
    it = f.clauses.iter_mut!
    loop
      Some clause = it.next! else break
      each = clause.patterns.iter_mut!
      loop
        Some p = each.next! else break
        mark_pattern p mutable
    ()

owns : &voltaic_ast.Param -> bool
owns p = p.ty.as_ref!.is_some_and (t -> not t.text.trim!.starts_with '&')

pub(crate) mark_pattern : &mut Pattern -> &[Span] -> ()
mark_pattern p mutable =
  | p is Pattern.Binding id and mutable.contains (&id.span) and not id.text.starts_with "mut " =
    id.text = format "mut {id.text}"
  | p is Pattern.Apply { args, .. }                                                            =
    it = args.iter_mut!
    loop
      Some inner = it.next! else break
      mark_pattern inner mutable
  | p is Pattern.Tuple { items, .. } or Pattern.Slice { items, .. }                            =
    it = items.iter_mut!
    loop
      Some inner = it.next! else break
      mark_pattern inner mutable
  | p is Pattern.Or alternatives                                                               =
    it = alternatives.iter_mut!
    loop
      Some inner = it.next! else break
      mark_pattern inner mutable
  | p is Pattern.As { inner, .. }                                                              = mark_pattern inner mutable
  | p is Pattern.Record { fields, .. }                                                         =
    it = fields.iter_mut!
    loop
      Some field = it.next! else break
      | &mut field.pattern is Some inner = mark_pattern inner mutable
  | _                                                                                          = ()
```

`uses_in` lists the mutating uses in an item: a function, the methods of an instance or a
class, or a test. `binding_reached` is the binder of the `let` a use needs `mut` on, when
it does. It is never the receiver: `self`'s mode is the one its signature spells, and a
receiver its member's equation leaves implicit shares a span with the first parameter the
equation does bind, so marking it would mark that parameter
([#743](https://github.com/Industrial/voltaic/issues/743)). And `reached_binder` resolves the use's name to the innermost binder of that name
in scope where it is used, as the query layer resolves a reference.

```voltaic
uses_in : &Item -> Vec voltaic_lattice.Mutation
uses_in item =
  found = Vec.new!
  | item is Item.Fn f           = found.extend (voltaic_lattice.mutations_of $ f.clauses.as_slice!)
  | item is Item.Instance block =
    it = block.members.iter!
    loop
      Some member = it.next! else break
      | member is ClassMember.Method f = found.extend (voltaic_lattice.mutations_of $ f.clauses.as_slice!)
  | item is Item.Class block    =
    it = block.members.iter!
    loop
      Some member = it.next! else break
      | member is ClassMember.Method f = found.extend (voltaic_lattice.mutations_of $ f.clauses.as_slice!)
  | item is Item.Test t         =
    it = t.body.stmts.iter!
    loop
      Some stmt = it.next! else break
      found.extend (voltaic_lattice.mutations_in $ &stmt.expr)
  | _                           = ()
  found

binding_reached : &voltaic_lattice.Mutation -> &voltaic_lattice.Query -> Option Span
binding_reached used query =
  binder = reached_binder used query
  site   = binder.1
  | used.name == "self" or site != voltaic_lattice.Site.Let and site != voltaic_lattice.Site.Parameter and site != voltaic_lattice.Site.Matched or site != voltaic_lattice.Site.Let and used.touch == voltaic_lattice.Touch.Named = None
  | _                                                                                                                                                                                                                             =
    typing = query.type_at binder.0.0
    held   = typing.ty
    | needs_mut used (&held) query = Some binder.0
    | _                            = None

reached_binder : &voltaic_lattice.Mutation -> &voltaic_lattice.Query -> Option (Span, voltaic_lattice.Site)
reached_binder used query =
  found = (query.report.store.locals!.iter!.filter (l -> l.name == used.name and l.reaches used.at.0)).min_by_key (l -> (l.visible.1 - l.visible.0, usize.MAX - l.span.0))
  found.map (l -> (l.span, l.site))
```

`needs_mut` decides one use against the type its binding holds. `holds_value` is a type
that is neither a reference nor unsettled. `takes_unique_self` asks whether a method on a
receiver of that type takes `&mut self`: a method of this file whose receiver Lattice
inferred or the source wrote unique, or a std method by
[`std_receiver`](../../voltaic-lattice/vlt/std_receiver.vlt.md)'s rows. The receiver's
type is the place's own when Lattice recorded one, and the binding's otherwise.

```voltaic
needs_mut : &voltaic_lattice.Mutation -> &Ty -> &voltaic_lattice.Query -> bool
needs_mut used held query =
  | &used.touch is voltaic_lattice.Touch.Calls method =
    receiver =
      | used.place == used.at = held.clone!
      | _                     = (query.type_of used.place).unwrap_or Ty.Nil
    holds_value held and holds_value (&receiver) and takes_unique_self (&receiver) method.as_str! query
  | _                                                 =
    | used.touch == voltaic_lattice.Touch.Through = holds_value held
    | _                                           = true

holds_value : &Ty -> bool
holds_value t =
  | t is Ty.Con { name, .. } = name != "&" and name != "&mut"
  | _                        = false

takes_unique_self : &Ty -> &str -> &voltaic_lattice.Query -> bool
takes_unique_self receiver method query =
  | receiver is Ty.Con { name, .. } =
    short = (name.rsplit "::").next!.unwrap_or name
    own   = query.report.definitions.iter!.any (d -> d.name == method and d.owner.as_deref!.is_some_and (o -> (o.rsplit "::").next!.unwrap_or o == short) and d.receiver! == Some Mode.Unique)
    own or voltaic_lattice.takes_unique_by name method (&query.report.known)
  | _                               = false
```

## Arguments a callee borrows

`borrow_arguments` is #514's inference
([doc 141 §6](<../../../docs/140 - 141 - What Is Implicit.md#6-514--borrows-inferred-at-call-sites>)):
an argument written bare is borrowed when the callee's parameter type is a reference to the
argument's type, by doc 141 §6.2's table. The parameter types are the callee's written
signature in this file, or the signature the declarations hold for it, which is where a
sibling's sidecar, a dependency's and `std`'s are absorbed. Everything this cannot settle is
passed as written, and rustc's error names the argument: a parameter whose type holds a type
variable, an `impl` or a `dyn`; an argument whose type Lattice did not settle; and an
argument whose binder is not a `let` or a parameter with a written type, since a parameter
inference may yet turn into a borrow already holds one. Each call is listed once by
`macro_names`' collecting pass, and the arguments it borrows are rewritten by `borrow_site`.

```voltaic
pub(crate) borrow_arguments : &mut Program -> &Path -> &voltaic_lattice.Query -> ()
borrow_arguments program from query =
  lent = lent_spans program from query
  lend program lent

pub(crate) lent_spans : &mut Program -> &Path -> &voltaic_lattice.Query -> Vec (Span, bool)
lent_spans program from query =
  calls = RefCell.new $ Vec.new!
  crate.visit.rewrite_program program (Pass.Calls $ &calls)
  lent = Vec.new!
  it = calls.into_inner!.into_iter!
  loop
    Some call = it.next! else break
    lent.extend (lent_in (&call) program from query)
  lent

lend : &mut Program -> Vec (Span, bool) -> ()
lend program lent =
  | lent.is_empty! = ()
  | _              =
    sites = Sites
      rows: Vec.new!
      held: RefCell.new $ Vec.new!
      mutable: Vec.new!
      lent: RefCell.new lent
      bound: RefCell.new $ Vec.new!
      moving: Vec.new!
      owned: RefCell.new $ Vec.new!
      closures: RefCell.new $ Vec.new!
    crate.visit.rewrite_program program (Pass.Borrow $ &sites)
    ()
```

Lattice gives a bare argument to a `&T` parameter the type it was bound with, not the
parameter's: `lent_arguments` in
[the solve loop](../../voltaic-lattice/vlt/driver.vlt.md) unifies the referent with the
argument's own type when the argument is already a value of the referent's constructor, and
waits on an argument that is still a hole until the calls are released. So a borrow is
decided from the first solve alone: an argument whose type reached a value is borrowed, and
one that stayed a hole, or was settled to the reference itself, is passed as written.
`lend` writes a list of borrows into a program.

`lent_in` lists the arguments of one call to borrow, each with whether the borrow is
`&mut`: a call of a function by name or path, through `parameters_of`, or a method call,
through `method_parameters`. `parameters_of` reads the callee's parameter types, `None` for
one that is not to be read: absent, or holding a type variable: this file's written signature,
the declarations' (a dependency's or `std`'s), or, for a name imported from `crate::`, the
signature the sibling's sidecar publishes (`sibling_parameters`). `method_parameters` reads
them off the method of the receiver's type: this file's written signature for it, without the
receiver, or the member scheme the declarations hold for a dependency's or `std`'s type.

```voltaic
lent_in : &Expr -> &Program -> &Path -> &voltaic_lattice.Query -> Vec (Span, bool)
lent_in call program from query = 'done
  | call is Expr.Dot { name, args, span, .. } = lent_from args.as_slice! (method_parameters (&name.text) (*span) query) query
  | _                                         =
    Expr::Call {
      callee,
      args,
      ..
    } = call else break 'done Vec.new!
    name =
      | &**callee is Expr.Ident id          = id.text.clone!
      | &**callee is Expr.Path { text, .. } = text.clone!
      | _                                   =
        break 'done Vec.new!
    lent_from args.as_slice! (parameters_of (&name) program from query) query

lent_from : &[Expr] -> Vec (Option Ty) -> &voltaic_lattice.Query -> Vec (Span, bool)
lent_from args params query =
  found = Vec.new!
  | params.len! != args.len! = found
  | _                        =
    it = args.iter!.zip params.iter!
    loop
      Some pair = it.next! else break
      | lent_as pair.0 pair.1 query is Some lent and lent.1 = found.push (pair.0.span!, lent.0)
    found

parameters_of : &str -> &Program -> &Path -> &voltaic_lattice.Query -> Vec (Option Ty)
parameters_of name program from query = 'done
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f and f.owner.is_none! and f.name.text == name =
      variables = voltaic_lattice.type_variables $ &f.sig
      break 'done (f.sig.params.iter!.map (p -> (p.ty.as_ref!.map voltaic_lattice.read).filter (t -> plain t $ variables.as_slice!))).collect!
  | query.report.known.external.iter!.find (e -> e.0 == name) is Some declared =
    found = Vec.new!
    at    = declared.1.clone!
    loop
      Ty::Con {
        name = arrow,
        args,
      } = at.clone! else break
      | arrow != voltaic_lattice.ARROW or args.len! != 2 =
        break
      held = args[0].clone!
      | plain (&held) $ declared.2.as_slice! = found.push (Some held)
      | _                                    = found.push None
      at = args[1].clone!
    found
  | _                                                                          = sibling_parameters name program from

sibling_parameters : &str -> &Program -> &Path -> Vec (Option Ty)
sibling_parameters name program from = 'done
  imports = crate.dependency.imported_paths program
  | imports.iter!.find (p -> p.1 == name and p.0.starts_with "crate::") is Some pair =
    segments : Vec &str = (pair.0.split "::").collect!
    last = segments[segments.len! - 1]
    unit =
      | segments.len! >= 3 = segments[segments.len! - 2]
      | _                  = ""
    | crate.resolve.vlt_above from is Some dir =
      paths = Vec.new!
      crate.resolve.gather (&dir) $ &mut paths
      paths.sort!
      it = paths.iter!
      loop
        Some path = it.next! else break
        | not unit.is_empty! and crate.resolve.module_stem path != unit = ()
        | std.fs.read_to_string path is Ok text                         =
          published = voltaic_lattice.read_sidecar $ &text
          | published.published.iter!.find (p -> p.name == last) is Some p =
            typed = voltaic_lattice.from_text $ &(voltaic_lattice.Judgement.read $ &p.judgement).ty
            break 'done readable_parameters (&typed) false
      Vec.new!
    | _                                        = Vec.new!
  | _                                                                                = Vec.new!

method_parameters : &str -> Span -> &voltaic_lattice.Query -> Vec (Option Ty)
method_parameters name span query =
  | voltaic_lattice.receiver_owner (&query.report.store) (&query.outcome) span is Some owner =
    short = ((owner.rsplit "::").next!.unwrap_or owner.as_str!).to_string!
    own   = query.report.definitions.iter!.find (d -> d.name == name and d.owner.as_deref!.is_some_and (o -> (o.rsplit "::").next!.unwrap_or o == short))
    | own is Some d =
      | d.declared! is Some written = readable_parameters (&written) $ not d.receiverless
      | _                           = Vec.new!
    | _             =
      | query.report.known.foreign_scheme (&owner) name is Some scheme = readable_parameters scheme true
      | _                                                              = Vec.new!
  | _                                                                                        = Vec.new!

readable_parameters : &Ty -> bool -> Vec (Option Ty)
readable_parameters arrow receiver =
  found = Vec.new!
  at    = arrow.clone!
  loop
    Ty::Con {
      name,
      args,
    } = at.clone! else break
    | name != voltaic_lattice.ARROW or args.len! != 2 =
      break
    held = args[0].clone!
    | plain (&held) $ &[] = found.push (Some held)
    | _                   = found.push None
    at = args[1].clone!
  | receiver and not found.is_empty! =
    _ = found.remove 0
  found
```

`lent_as` decides one argument: `None` to pass it as written, or whether the borrow is
`&mut` and whether the argument's type settles it. Only a place is borrowed, a name or a field
or index rooted at one, so `&mut` always has one. `reached_by` is the argument's binder, as
`reached_binder` finds a mutated one; a parameter is borrowed only in a function whose signature
is written (`signed`). A name Lattice typed no expression for, as it types
no argument of most method calls, takes the type of its binder (`bound_type`).

```voltaic
lent_as : &Expr -> &Option Ty -> &voltaic_lattice.Query -> Option (bool, bool)
lent_as arg param query = 'done
  declared = param.as_ref!?
  Ty::Con {
    name,
    args,
  } = declared else break 'done None
  | name != "&" and name != "&mut" or args.len! != 1 = None
  | _                                                =
    | arg is Expr.Unary { .. } = None
    | _                        =
      root  = place_root arg
      local = reached_by root query
      | local.site != voltaic_lattice.Site.Let and not (local.site == voltaic_lattice.Site.Parameter and signed (&local) query) = None
      | _                                                                                                                       =
        unique  = name == "&mut"
        seen    = (query.type_of arg.span!).or_else (-> bound_type arg (&local) query)
        settled = seen.is_some_and (held -> holds_value (&held) and same_or_coerced (&args[0]) (&held))
        Some (unique, settled)

place_root : &Expr -> Option (&voltaic_ast.Ident)
place_root (Expr.Ident name) = Some name
place_root (Expr.Field { recv, .. }) = place_root recv
place_root (Expr.Index { recv, .. }) = place_root recv
place_root _ = None

reached_by : &voltaic_ast.Ident -> &voltaic_lattice.Query -> Option voltaic_lattice.Local
reached_by root query = ((query.report.store.locals!.iter!.filter (l -> l.name == root.text and l.reaches root.span.0)).min_by_key (l -> (l.visible.1 - l.visible.0, usize.MAX - l.span.0))).cloned!

signed : &voltaic_lattice.Local -> &voltaic_lattice.Query -> bool
signed local query = query.report.definitions.iter!.any (d -> d.written.is_some! and d.span.0 <= local.span.0 and local.span.0 < d.span.1)

bound_type : &Expr -> &voltaic_lattice.Local -> &voltaic_lattice.Query -> Option Ty
bound_type (Expr.Ident _) local query = (query.type_at local.span.0).map (typing -> typing.ty)
bound_type _ _ _ = None
```

`plain` is a type with nothing in it the table cannot read: no hole, no type variable, no
`impl` or `dyn`. A type variable is a lower-case name that is not a primitive. `same_or_coerced`
is the table's two borrowing rows: the referent is the argument's type, or one rustc's deref
coercion reaches from it. `fits` is the first: the same constructor, by its last path
segment, with arguments that fit, where a hole fits anything, because an element type
nothing has read yet does not make a value a reference.

```voltaic
pub(crate) const PRIMITIVES : &[&str] = &["bool", "char", "str", "i8", "i16", "i32", "i64", "i128", "isize", "u8", "u16", "u32", "u64", "u128", "usize", "f32", "f64"]

plain : &Ty -> &[String] -> bool
plain t variables =
  | t is Ty.Con { name, args, .. } =
    variable = args.is_empty! and not PRIMITIVES.contains (&name.as_str!) and name.chars!.all (c -> c.is_ascii_lowercase!)
    not variable and not variables.contains name and not name.starts_with "impl " and not name.starts_with "dyn " and args.iter!.all (a -> plain a variables)
  | t is Ty.Nil                    = true
  | _                              = false

same_or_coerced : &Ty -> &Ty -> bool
same_or_coerced referent seen =
  | fits referent seen = true
  | _                  =
    wanted  = short_name referent
    offered = short_name seen
    shown   = referent.to_string!
    element = (shown.trim_start_matches '[').trim_end_matches ']'
    held    = only_argument seen
    wanted == "str" and offered == "String" or wanted == "Path" and offered == "PathBuf" or wanted == "OsStr" and offered == "OsString" or shown.starts_with '[' and offered == "Vec" and held.as_ref!.is_some_and (h -> is_hole h or h.to_string! == element) or offered == "Box" and held.as_ref!.is_some_and (h -> fits referent h)

fits : &Ty -> &Ty -> bool
fits wanted seen =
  | is_hole wanted or is_hole seen or wanted == seen or voltaic_lattice.congruent wanted seen = true
  | wanted is Ty.Con { args = left_args, .. } and seen is Ty.Con { args = right_args, .. }    = short_name wanted == short_name seen and left_args.len! == right_args.len! and (left_args.iter!.zip right_args.iter!).all (pair -> fits pair.0 pair.1)
  | _                                                                                         = false

is_hole : &Ty -> bool
is_hole t = t is Ty.Hole _

only_argument : &Ty -> Option Ty
only_argument t =
  | t is Ty.Con { args, .. } and args.len! == 1 = Some $ args[0].clone!
  | _                                           = None

short_name : &Ty -> String
short_name t =
  | t is Ty.Con { name, .. } = ((name.rsplit "::").next!.unwrap_or name).to_string!
  | _                        = String.new!
```

## What the migrator may delete

The 4.0 rewrites `borrow` and `mut` delete what these inferences would write anyway, and
ask this page which ones those are, so neither needs a compile per candidate.
`inferring` prepares a Voltaic text as the analysis does up to Lattice, walks and solves it,
and answers the program with its query, or `None` for a text that does not parse. It takes
[`analyse_with`](annotate.vlt.md)'s steps in `analyse_with`'s order, the upstream
declarations, the second solve and the propagate attribute's rewalk included, so the query it
asks is the one the inference answers when the file is built: a query asked of less, as it
was until #688, settled arguments the build left open, and the rewrite deleted a `&` the
build did not write back. That was most of the 115 files `borrow` refused.
`written_borrows` lists, for each argument written `&x` or `&mut x` that `lent_as` would
borrow the same way written bare, the span to replace and the span of the bare argument
that replaces it; an argument written `(&x)` loses its parentheses with its `&`.
`written_in` reads one call, and asks what `lent_from` asks, that the argument's type was
settled: an argument the inference leaves as written is one whose `&` must stay. Until #688
it did not ask, leaving the proof to the page's gate, which refuses the whole file for one
such `&`. `written_borrows` answers every call, with the deletions in it, so the rewrite can
compare calls spelled alike, and reads only calls inside a definition whose signature is
written or which takes no arguments, as `main` (`in_signed`): in an unsigned one that takes
arguments the written `&` is part of the evidence its parameter types are inferred from, and deleting it can leave a signature with no Rust spelling
(`VLT0128` in `lattice/hypothesis` and `cli/migrate_command`). `lent_spans` is the list of
arguments the inference borrows, which `borrow_arguments` writes and the rewrite checks its
result against.
`written_muts` lists the spans of the bindings written `mut` that `mutable_bindings` would
make `mut` anyway.

```voltaic
pub(crate) inferring : &Path -> &str -> Option (Program, voltaic_lattice.Query)
inferring path text =
  | voltaic_parser.parse_source_accepting_self text is Ok parsed =
    program = parsed
    | not (crate.dotted.resolve_dotted (&mut program) path).is_empty! or not (crate.provide.provide (&mut program) path).is_empty! = None
    | _                                                                                                                            =
      _ = crate.open_record.open $ &mut program
      _ = crate.publish.inject (&mut program) path
      crate.settle_members_at (&mut program) path
      imported = crate.fold.imported_arities (&program) path
      crate.fold.fold_dollars_with (&mut program) $ imported.as_slice!
      crate.fold.call_bare_nullaries (&mut program) $ imported.as_slice!
      _ = crate.macro_names.recognise_macros_at (&mut program) path
      crate.awaited.infer_async $ &mut program
      crate.lazy.mark_imports (&mut program) path
      _             = crate.resumable_machine.prepare $ &mut program
      mut found     = voltaic_lattice.walk_with (&program) (&crate.dependency.dependency_signatures (&program) path)
      mut published = crate.resolve.upstream (&program) path
      published.implements = found.known.implements.clone!
      found.known.members.extend published.members.clone!
      found.known.types.extend (published.types.iter!.cloned!)
      found.known.fallible.extend published.fallible.clone!
      first   = voltaic_lattice.solve_with (&found.store) (&found.known)
      foreign = crate.resolve.declared_elsewhere (&program) path (&first) (&mut found.known)
      outcome =
        | not foreign = first
        | _           = voltaic_lattice.solve_with (&found.store) (&found.known)
      refilled = crate.sibling.refilled (&program) path (&published) (found, outcome)
      found    = refilled.0
      outcome  = refilled.1
      | crate.discharge.opted_in $ &program =
        again   = crate.annotate.propagated_walk (&mut program) path (&found.known) $ &published
        found   = again.0
        outcome = again.1
      Some (program, voltaic_lattice.Query report: found outcome: outcome)
  | _                                                            = None

pub(crate) written_borrows : &mut Program -> &Path -> &voltaic_lattice.Query -> Vec (Span, Vec (Span, Span))
written_borrows program from query =
  calls = RefCell.new $ Vec.new!
  crate.visit.rewrite_program program (Pass.Calls $ &calls)
  found = Vec.new!
  it = calls.into_inner!.into_iter!
  loop
    Some call = it.next! else break
    at = call.span!
    | in_signed at query = found.push (at, written_in (&call) program from query)
    | _                  = found.push (at, Vec.new!)
  found

in_signed : Span -> &voltaic_lattice.Query -> bool
in_signed at query = query.report.definitions.iter!.any (d -> (d.written.is_some! or not takes_arguments (&d.ty)) and d.span.0 <= at.0 and at.1 <= d.span.1)

takes_arguments : &Ty -> bool
takes_arguments t =
  | t is Ty.Con { name, .. } = name == voltaic_lattice.ARROW
  | _                        = false

written_in : &Expr -> &Program -> &Path -> &voltaic_lattice.Query -> Vec (Span, Span)
written_in call program from query = 'done
  found = Vec.new!
  Expr::Call {
    callee,
    args,
    ..
  } = call else break 'done found
  name =
    | &**callee is Expr.Ident id          = id.text.clone!
    | &**callee is Expr.Path { text, .. } = text.clone!
    | _                                   =
      break 'done found
  params = parameters_of (&name) program from query
  | params.len! != args.len! = found
  | _                        =
    it = args.iter!.zip params.iter!
    loop
      Some pair = it.next! else break
      bare =
        | pair.0 is Expr.Paren { inner, .. } = inner.as_ref!
        | _                                  = pair.0
      | bare is Expr.Unary { op, operand, .. } and (*op == UnaryOp.Ref or *op == UnaryOp.RefMut) and lent_as operand pair.1 query is Some lent and lent.1 and lent.0 == (*op == UnaryOp.RefMut) = found.push (pair.0.span!, operand.span!)
      | _                                                                                                                                                                                       = ()
    found

pub(crate) written_muts : &mut Program -> &voltaic_lattice.Query -> Vec Span
written_muts program query =
  inferred = mutable_bindings program query
  sites = Sites
    rows: Vec.new!
    held: RefCell.new $ Vec.new!
    mutable: Vec.new!
    lent: RefCell.new $ Vec.new!
    bound: RefCell.new $ Vec.new!
    moving: Vec.new!
    owned: RefCell.new $ Vec.new!
    closures: RefCell.new $ Vec.new!
  crate.visit.rewrite_program program (Pass.Borrow $ &sites)
  ((sites.bound.into_inner!.into_iter!.filter (at -> at.3 and inferred.contains (&at.1))).map (at -> at.0)).collect!
```

## Closures made `move`

`make_moving` writes [`moving_closures`](capture.vlt.md)'s answer into the program, and
`owned_in` lists the names an expression writes `x@owned`, with their spans, through the
same hook.

```voltaic
pub(crate) make_moving : &mut Program -> Vec Span -> ()
make_moving program moving =
  | moving.is_empty! = ()
  | _                =
    sites = Sites
      rows: Vec.new!
      held: RefCell.new $ Vec.new!
      mutable: Vec.new!
      lent: RefCell.new $ Vec.new!
      bound: RefCell.new $ Vec.new!
      moving: moving
      owned: RefCell.new $ Vec.new!
      closures: RefCell.new $ Vec.new!
    crate.visit.rewrite_program program (Pass.Borrow $ &sites)
    ()

pub(crate) owned_in : &Expr -> Vec (String, Span)
owned_in e =
  sites = Sites
    rows: Vec.new!
    held: RefCell.new $ Vec.new!
    mutable: Vec.new!
    lent: RefCell.new $ Vec.new!
    bound: RefCell.new $ Vec.new!
    moving: Vec.new!
    owned: RefCell.new $ Vec.new!
    closures: RefCell.new $ Vec.new!
  copy = e.clone!
  crate.visit.rewrite_expr (&mut copy) (Pass.Borrow $ &sites)
  sites.owned.into_inner!
```

`closures_of` lists every closure in the program, through the same hook.

```voltaic
pub(crate) closures_of : &Program -> Vec Expr
closures_of program =
  sites = Sites
    rows: Vec.new!
    held: RefCell.new $ Vec.new!
    mutable: Vec.new!
    lent: RefCell.new $ Vec.new!
    bound: RefCell.new $ Vec.new!
    moving: Vec.new!
    owned: RefCell.new $ Vec.new!
    closures: RefCell.new $ Vec.new!
  copy = program.clone!
  crate.visit.rewrite_program (&mut copy) (Pass.Borrow $ &sites)
  sites.closures.into_inner!
```

## What the editor shows

`implicit_marks` answers, for a document, each place the emitter writes what the source
does not spell, for [the language server's inlay hints](../../voltaic-lsp/vlt/implicit.vlt.md)
(doc 141 §2): the byte offset, the text the Rust has there, and what inferred it. A borrow
is `&` or `&mut ` before its argument (#514), a binding made `mut` is `mut ` before its
binder (#518), a closure made `move` is `move ` before it (#519), and a call that passes its
error up is `?` after it (#513,
[doc 140 §7.5](<../../../docs/140 - 141 - What Is Implicit.md#75-diagnostics>)), at each
site [`propagation_edits`](discharge.vlt.md) marks. It runs the same
inferences as the build, in the build's order: the borrows are lent first, because an
inferred `&mut` is itself a mutating use. A literate page is read through its Voltaic text,
which keeps every line: an offset there is moved to the same line and column of the page
(`on_source`).

```voltaic
pub implicit_marks : &Path -> &str -> Vec (usize, String, &'static str)
implicit_marks path source =
  text = crate.literate.voltaic_text path $ source.to_string!
  | (inferring path $ &text) is Some inferred =
    mut program = inferred.0
    query       = inferred.1
    mut found   = Vec.new!
    lent        = Vec.new!
    it = (calls_of $ program).into_iter!
    loop
      Some call = it.next! else break
      lent.extend (lent_in (&call) program path $ query)
    each = lent.iter!
    loop
      Some borrow = each.next! else break
      shown =
        | borrow.1 = "&mut "
        | _        = "&"
      found.push (borrow.0.0, shown.to_string!, "borrowed from the callee's parameter type (#514)")
    lend program lent
    written : Vec Span = (((bindings_of $ program).into_iter!.filter (b -> b.3)).map (b -> b.1)).collect!
    muts = (mutable_bindings program $ query).into_iter!
    loop
      Some at = muts.next! else break
      | not written.contains (&at) = found.push (at.0, "mut ".to_string!, "a use mutates this binding (#518)")
    moves = (crate.capture.moving_closures (&program) (&query)).into_iter!
    loop
      Some at = moves.next! else break
      found.push (at.0, "move ".to_string!, "this closure escapes and would borrow a capture (#519)")
    | voltaic_parser.parse_source_accepting_self (&text) is Ok parsed =
      sites = (crate.discharge.propagation_edits (&parsed) path).marks.into_iter!
      loop
        Some site = sites.next! else break
        found.push (site.1, "?".to_string!, "this call can fail, and its error is passed up (#513)")
    found.sort!
    shown : Vec (usize, String, &'static str) = (found.into_iter!.map (m -> (on_source (&text) source m.0, m.1, m.2))).collect!
    shown
  | _                                         = Vec.new!

on_source : &str -> &str -> usize -> usize
on_source text source at =
  before        = (text.get (0..at)).unwrap_or ""
  line          = (before.matches '\n').count!
  column        = at - (before.rfind '\n').map_or 0 (+ 1)
  start : usize = (((source.split_inclusive '\n').take line).map (l -> l.len!)).sum!
  start + column
```

`calls_of` collects every call in a program, and `within` says whether one span lies inside
another; both are shared with [`mode_help`](mode_help.vlt.md).

```voltaic
pub(crate) calls_of : &Program -> Vec Expr
calls_of program =
  copy  = program.clone!
  calls = RefCell.new $ Vec.new!
  crate.visit.rewrite_program (&mut copy) (Pass.Calls $ &calls)
  calls.into_inner!

pub(crate) within : Span -> Span -> bool
within inner outer = outer.0 <= inner.0 and inner.1 <= outer.1
```
