# Names bound in a body, with their extent

A specialised copy of a function must not rename a use of something the body itself
binds. `bound_in` answers the question that takes: for an item, every name bound
inside it together with the span over which the binding is in scope.
[`specialise`](specialise.vlt.md) is the caller.

`bound_in` handles each kind of item, and `bound_in_fn` one function.

```voltaic
import std::cell::Cell

import voltaic_ast::Span

pub(crate) bound_in : &mut Item -> Vec (String, Span)
bound_in item =
  names = RefCell::new $ Vec::new ()
  | item is Item::Test t = block_scopes (&t.body) $ &names

  | item is Item::Fn f           = bound_fn f $ &names
  | item is Item::Instance block =
    mut it = block.members.iter_mut ()
    loop
      Some member = it.next () else break
      | member is ClassMember::Method f = bound_fn f $ &names
    ()
  | item is Item::Class block    =
    mut it = block.members.iter_mut ()
    loop
      Some member = it.next () else break
      | member is ClassMember::Method f = bound_fn f $ &names
    ()
  | _                            = crate::visit::rewrite_item item (Pass::Binders $ &names)
  names.into_inner ()

pub(crate) bound_in_fn : &mut FnDecl -> Vec (String, Span)
bound_in_fn f =
  names = RefCell::new $ Vec::new ()
  bound_fn f $ &names
  names.into_inner ()
```

`clause_scopes` gives each pattern binder of a clause the clause's whole extent.
`block_scopes`, `row_scopes` and `condition_scopes` give a `let`-style binder the rest
of its block, and a binder introduced by a condition the body it guards.

```voltaic
bound_fn : &mut FnDecl -> &RefCell (Vec (String, Span)) -> ()
bound_fn f names =
  clause_scopes f names
  crate::visit::rewrite_fn f (Pass::Binders names)
  ()

clause_scopes : &FnDecl -> &RefCell (Vec (String, Span)) -> ()
clause_scopes f names =
  mut it = f.clauses.iter ()
  loop
    Some clause = it.next () else break
    mut end = clause.span.1
    mut it1 = clause.wheres.iter ()
    loop
      Some stmt = it1.next () else break
      end := stmt.span.1.max end
    | &clause.body is ClauseBody::Plain block  =
      end := (extent block).1.max end
    | &clause.body is ClauseBody::Guarded rows =
      mut it1 = rows.iter ()
      loop
        Some row = it1.next () else break
        end := ((extent $ &row.body).1.max row.span.1).max end
      ()
    whole = (clause.span.0, end)
    mut it1 = clause.patterns.iter ()
    loop
      Some p = it1.next () else break
      scoped (p.binders ()) whole names
    mut it1 = clause.wheres.iter ()
    loop
      Some stmt = it1.next () else break
      scoped (introduced $ &stmt.expr) whole names
    | &clause.body is ClauseBody::Plain block  = block_scopes block names
    | &clause.body is ClauseBody::Guarded rows =
      mut it1 = rows.iter ()
      loop
        Some row = it1.next () else break
        row_scopes row names
      ()
  ()

scoped : Vec String -> Span -> &RefCell (Vec (String, Span)) -> ()
scoped found within names =
  mut it = found.into_iter ()
  loop
    Some name = it.next () else break
    names.borrow_mut ().push (name, within)
  ()

introduced : &Expr -> Vec String
introduced (Expr::Binding b) = b.pattern.binders ()
introduced (Expr::Await { pattern = Some p, .. }) = p.binders ()
introduced (Expr::Draw { name, .. }) = vec! \-> name.text.clone ()
introduced _ = Vec::new ()

block_scopes : &Block -> &RefCell (Vec (String, Span)) -> ()
block_scopes body names =
  end = (extent body).1
  mut it = body.stmts.iter ()
  loop
    Some stmt = it.next () else break
    scoped (introduced $ &stmt.expr) (stmt.span.1, end) names
  ()

extent : &Block -> Span
extent body =
  | body.stmts.last () is Some last = (body.span.0, last.span.1.max body.span.1)
  | body.stmts.last () is None      = body.span

row_scopes : &Guard -> &RefCell (Vec (String, Span)) -> ()
row_scopes row names =
  | &row.condition is Some condition = condition_scopes condition (extent $ &row.body) names
  block_scopes (&row.body) names
  ()

condition_scopes : &Condition -> Span -> &RefCell (Vec (String, Span)) -> ()
condition_scopes condition body names =
  mut it = condition.operands.iter ()
  loop
    Some operand = it.next () else break
    | operand is ConditionOperand::Pattern { pattern, source } = scoped (pattern.binders ()) (source.span ().1, body.1) names
  ()

owned_blocks : &Expr -> Vec (&Block)
owned_blocks e =
  | e is Expr::Do { body, .. } or Expr::Block { body, .. } or Expr::AsyncBlock { body, .. } or Expr::UnsafeBlock { body, .. } or Expr::TryBlock { body, .. } or Expr::BindBlock { body, .. } = [body] : Vec (&Block)
  | e is Expr::Binding b                                                                                                                                                                     = b.r#otherwise.iter ().collect ()
  | _                                                                                                                                                                                        = e.statement_blocks ()
```

`bound_site` is the hook that finds the binders inside expressions: lambdas, `case`
arms and nested blocks.

```voltaic
pub(crate) bound_site : &Expr -> &RefCell (Vec (String, Span)) -> ()
bound_site e names =
  mut it = (owned_blocks e).into_iter ()
  loop
    Some body = it.next () else break
    block_scopes body names
  | e is Expr::Lambda { params, body, .. }            =
    mut it = params.iter ()
    loop
      Some p = it.next () else break
      names.borrow_mut ().push (p.name.text.clone (), body.span ())
    ()
  | e is Expr::Case { arms, .. }                      =
    mut it = arms.iter ()
    loop
      Some arm = it.next () else break
      covered = (arm.span.0, arm.body.span ().1.max arm.span.1)
      scoped (arm.pattern.binders ()) covered names
      | &arm.r#guard is Some condition = condition_scopes condition covered names
    ()
  | e is Expr::If { condition, then_block, .. }       = condition_scopes condition (extent then_block) names
  | e is Expr::For { binder, body, .. }               = names.borrow_mut ().push (binder.text.clone (), extent body)
  | e is Expr::Comprehension { qualifiers, span, .. } =
    mut it = qualifiers.iter ()
    loop
      Some q = it.next () else break
      | q is Qualifier::Draw { pattern, .. } = scoped (pattern.binders ()) (*span) names
    ()
  | e is Expr::Ladder { rows, .. }                    =
    mut it = rows.iter ()
    loop
      Some row = it.next () else break
      row_scopes row names
    ()
  | e is Expr::Item { item, .. }                      =
    | item.as_ref () is Item::Fn f = clause_scopes f names
    ()
  | _                                                 = ()
  ()
```

## A binder in a member may not reuse a field's name

Inside a member with a receiver, [#320](<../../../docs/MIGRATION.md#self-is-no-longer-a-keyword-320>)
puts the receiver's fields in scope as bare names and names the receiver `it`. A binder
that took a field's name, or `it`, would make a bare name mean two things, and
[#497](https://github.com/Industrial/voltaic/issues/497) is what that costs: `voltaic fmt`
misread such a member and wrote the retired `self` back. `field_shadows` refuses each such
binder with `VLT0302`, the rule [doc 140 §3](<../../../docs/140 - 141 - What Is Implicit.md#3-516--a-binder-in-a-member-may-not-reuse-a-fields-name>)
sets. A member without a receiver has no fields in scope, so `Counter::new count = …`
stays legal.

The parser places a record's members straight after it, so `shadows_among` remembers the
last `data` it passed and checks each member that follows. `receives` tells a member with a
receiver from one without, and `record_fields` lists the names a record puts in scope; a
type with several constructors puts none there, only `it`.

```voltaic
pub field_shadows : &mut Program -> Vec Unresolved
field_shadows program = shadows_among $ &mut program.items

shadows_among : &mut [Item] -> Vec Unresolved
shadows_among items =
  mut found = Vec::new ()
  mut owner : Option (String, Vec Ident) = None
  mut it = items.iter_mut ()
  loop
    Some item = it.next () else break
    | item is Item::Data d                         =
      owner := Some (d.name.text.clone (), record_fields d)
    | item is Item::Fn f && f.member && receives f =
      | &owner is Some held = found.extend (member_shadows f (&held.0) $ held.1.as_slice ())
    | item is Item::Module m                       =
      | &mut m.items is Some nested = found.extend (shadows_among nested)
    | _                                            = ()
  found

pub(crate) receives : &FnDecl -> bool
receives f = f.clauses.iter ().any (\c -> c.patterns.iter ().any is_receiver)

is_receiver : &Pattern -> bool
is_receiver (Pattern::Receiver { .. }) = true
is_receiver _ = false

pub(crate) record_fields : &DataDecl -> Vec Ident
record_fields d =
  | d.constructors.len () == 1 && &d.constructors[0].fields is ConstructorFields::Record listed = (listed.iter ().map (\field -> field.name.clone ())).collect ()
  | _                                                                                           = Vec::new ()
```

`member_shadows` checks one member: a binder named `it` reuses the receiver's name, and one
named like a field reuses the field's. The message names the kind of binder, and a second
label points at the field's declaration.

```voltaic
member_shadows : &mut FnDecl -> &str -> &[Ident] -> Vec Unresolved
member_shadows f owner fields =
  mut found = Vec::new ()
  mut it = (member_names f).into_iter ()
  loop
    Some site = it.next () else break
    | site.2 == READ || site.2 == SHORTHAND                              =
      continue
    | site.0 == "it"                                                     = found.push (receiver_shadow $ &site)
    | fields.iter ().find (\field -> field.text == site.0) is Some field = found.push (field_shadow owner field $ &site)
  found

field_shadow : &str -> &Ident -> &(String, Span, &'static str) -> Unresolved
field_shadow owner field site =
  note = format! \-> "`{site.0}` is declared here"
  Unresolved {
    name = format! \-> "rename it, for example `{site.0}_local`; inside a member, `{site.0}` already reads the field (#516)",
    shown = format! \-> "`{site.0}` is a field of `{owner}`, and a {site.2} of a member may not reuse it",
    span = site.1,
    code = Code::FieldShadow,
    related = vec! \-> (field.span, note),
  }

receiver_shadow : &(String, Span, &'static str) -> Unresolved
receiver_shadow site = Unresolved {
  name = "rename it, for example `each`; inside a member, `it` already names the receiver (#516)".to_string (),
  shown = format! \-> "`it` is the receiver of this member, and a {site.2} may not reuse it",
  span = site.1,
  code = Code::FieldShadow,
  related = Vec::new (),
}
```

`member_names` lists, for one member, every name it binds with the binder's own span and
kind, every bare field read, and every record shorthand `Point { x }`, which reads a local
of the field's name and is not a binder. The parser turns a bare field read into a read of
the receiver that keeps the field's span on both halves, which is how `is_bare_read` knows
one from a written `it.field`. `field_reads` answers the language server's question with the
same walk: where a member reads a field by its bare name.

```voltaic
const READ : &str = "field read"
const SHORTHAND : &str = "field shorthand"

pub field_reads : &mut Program -> Vec Span
field_reads program =
  mut found = Vec::new ()
  mut it = program.items.iter_mut ()
  loop
    Some item = it.next () else break
    Item::Fn f = item else continue
    | !f.member =
      continue
    found.extend (((member_names f).into_iter ().filter (\site -> site.2 == READ)).map (\site -> site.1))
  found

pub(crate) member_names : &mut FnDecl -> Vec (String, Span, &'static str)
member_names f =
  sites = RefCell::new $ Vec::new ()
  clause_sites f $ &sites
  crate::visit::rewrite_fn f (Pass::MemberNames $ &sites)
  sites.into_inner ()

is_bare_read : &Expr -> &Ident -> bool
is_bare_read (Expr::Ident held) name = held.text == "self" && held.span == name.span
is_bare_read _ _ = false
```

`clause_sites` takes a function's parameters and the binders of its guard rows,
`pattern_sites` every name a pattern binds, and `condition_sites` those of a condition's
`is` tests. `binder_site` is the hook the traversal calls at each expression, for the
binders inside a body.

```voltaic
clause_sites : &FnDecl -> &RefCell (Vec (String, Span, &'static str)) -> ()
clause_sites f sites =
  mut it = f.clauses.iter ()
  loop
    Some clause = it.next () else break
    mut it1 = clause.patterns.iter ()
    loop
      Some p = it1.next () else break
      pattern_sites p "parameter" sites
    | &clause.body is ClauseBody::Guarded rows =
      mut it1 = rows.iter ()
      loop
        Some row = it1.next () else break
        | &row.condition is Some condition = condition_sites condition sites
      ()
  ()

pattern_sites : &Pattern -> &'static str -> &RefCell (Vec (String, Span, &'static str)) -> ()
pattern_sites p kind sites =
  | own_binder p is Some name           = sites.borrow_mut ().push (name.text.clone (), name.span, kind)
  | p is Pattern::Record { fields, .. } =
    mut it = fields.iter ()
    loop
      Some field = it.next () else break
      | field.pattern.is_none () = sites.borrow_mut ().push (field.name.text.clone (), field.name.span, "punned field")
    ()
  mut it = (sub_patterns p).into_iter ()
  loop
    Some inner = it.next () else break
    pattern_sites inner kind sites
  ()

own_binder : &Pattern -> Option (&Ident)
own_binder (Pattern::Binding name or Pattern::NamedRest { name, .. } or Pattern::RefBinding { name, .. } or Pattern::As { name, .. }) = Some name
own_binder _ = None

sub_patterns : &Pattern -> Vec (&Pattern)
sub_patterns (Pattern::Apply { args, .. }) = args.iter ().collect ()
sub_patterns (Pattern::Tuple { items, .. } or Pattern::Slice { items, .. } or Pattern::Or items) = items.iter ().collect ()
sub_patterns (Pattern::As { inner, .. }) = vec! \-> inner.as_ref ()
sub_patterns (Pattern::Record { fields, .. }) = (fields.iter ().filter_map (\field -> field.pattern.as_ref ())).collect ()
sub_patterns (Pattern::Binary { fields, tail, .. }) =
  mut found : Vec (&Pattern) = (fields.iter ().map (\field -> &field.value)).collect ()
  found.extend (tail.as_deref ())
  found
sub_patterns _ = Vec::new ()

condition_sites : &Condition -> &RefCell (Vec (String, Span, &'static str)) -> ()
condition_sites condition sites =
  mut it = condition.operands.iter ()
  loop
    Some operand = it.next () else break
    | operand is ConditionOperand::Pattern { pattern, .. } = pattern_sites pattern "pattern binder" sites
  ()

pub(crate) binder_site : &Expr -> &RefCell (Vec (String, Span, &'static str)) -> ()
binder_site e sites =
  | e is Expr::Binding b                                                      = pattern_sites (&b.pattern) "local" sites
  | e is Expr::Await { pattern = Some p, .. }                                 = pattern_sites p "local" sites
  | e is Expr::Draw { name, .. }                                              = sites.borrow_mut ().push (name.text.clone (), name.span, "draw")
  | e is Expr::Is { pattern, .. }                                             = pattern_sites pattern "pattern binder" sites
  | e is Expr::If { condition, .. }                                           = condition_sites condition sites
  | e is Expr::Field { recv, name, .. } && is_bare_read (recv.as_ref ()) name = sites.borrow_mut ().push (name.text.clone (), name.span, READ)
  | e is Expr::Lambda { params, .. }                                          =
    mut it = params.iter ()
    loop
      Some p = it.next () else break
      sites.borrow_mut ().push (p.name.text.clone (), p.name.span, "lambda parameter")
    ()
  | e is Expr::Case { arms, .. }                                              =
    mut it = arms.iter ()
    loop
      Some arm = it.next () else break
      pattern_sites (&arm.pattern) "pattern binder" sites
      | &arm.r#guard is Some condition = condition_sites condition sites
    ()
  | e is Expr::For { binder, cursor, .. }                                     =
    sites.borrow_mut ().push (binder.text.clone (), binder.span, "draw")
    | cursor is Some held = sites.borrow_mut ().push (held.text.clone (), held.span, "loop cursor")
    ()
  | e is Expr::Comprehension { qualifiers, .. }                               =
    mut it = qualifiers.iter ()
    loop
      Some q = it.next () else break
      | q is Qualifier::Draw { pattern, .. } = pattern_sites pattern "draw" sites
    ()
  | e is Expr::Ladder { rows, .. }                                            =
    mut it = rows.iter ()
    loop
      Some row = it.next () else break
      | &row.condition is Some condition = condition_sites condition sites
    ()
  | e is Expr::Item { item, .. } && item.as_ref () is Item::Fn f              = clause_sites f sites
  | e is Expr::Record { fields, .. }                                          =
    mut it = fields.iter ()
    loop
      Some field = it.next () else break
      | field.value.is_none () = sites.borrow_mut ().push (field.name.text.clone (), field.name.span, SHORTHAND)
    ()
  | _                                                                         = ()
  ()
```

## Which `=` binds and which assigns

[#511](<../../../docs/140 - 141 - What Is Implicit.md#5-511--plain--reassigns-and--is-gone>)
gives a plain `target = value` two readings by where the target's name is bound: at the
same depth, the same statement list, or not at all, it binds a new name; bound in an
enclosing scope, an outer block, a loop or guard body's parent or a closure's enclosing
function, it assigns to that binding. A function's parameters, and the binders a pattern
row, a loop or a lambda introduces, are at the depth of the body they guard, so
`text = text.trim ()` there is the familiar rebinding. A local function is a fresh scope,
because a Rust `fn` item captures nothing. Inside a member, a bare name that is a field of
the receiver and is bound nowhere assigns to the field.

One walk answers three questions, so they cannot disagree about what a scope is. `Scopes`
holds a stack of frames, one per statement list, each the names bound there; `Reading`
says which question it is asked:

- `Shadows` reads a 3.x program and finds every inner-scope binding that the 4.0 reading
  would turn into an assignment. That is the inner-shadow half of
  [`shadow_rename`](migrate4/shadow_rename.vlt.md), which renames each one, with every use
  it reaches, before the meaning changes ([doc 140 §5.3](<../../../docs/140 - 141 - What Is Implicit.md#53-both-spellings-phase>)).
- `Flip` gives the build the 4.0 reading: each such binding becomes the `Assign` that `:=`
  has always parsed to, so Lattice, `mut` inference and the emitter see an assignment and
  need nothing new. A pattern that would assign some names and bind others is `VLT0303`.
- `Typos` reads as `Flip` does and keeps every new name an inner `=` binds, so the lint
  `VLT1008` can name the one that is never read and sits close to an outer name.

The shapes that can assign are a bare name, or a tuple of bare names and `_`, with no type,
no `else` and no `mut`. A typed binding cannot be a Rust assignment, a refutable one with
`else` cannot either, and `mut x = v` is the 3.x spelling of a fresh binding. `Shadows` also
counts the `mut` shape, because #518's rewrite deletes that `mut` later, and the binding
left behind would then assign.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub(crate) data Reading
  = Shadows
  | Flip
  | Typos

@derive Debug Clone
pub(crate) data Shadow
  pub(crate) name      String
  pub(crate) binder    Span
  pub(crate) uses      (Vec Span)
  pub(crate) shorthand (Vec Span)
  pub(crate) nested    bool
  pub(crate) near      (Option (String, Span))

pub(crate) data Scopes
  pub(crate) frames  (Vec (Vec (String, Option usize, Span)))
  pub(crate) found   (Vec Shadow)
  pub(crate) reading Reading
  pub(crate) fields  (Vec String)
  pub(crate) mixed   (Vec Unresolved)
  pub(crate) assigns (Vec (Span, &'static str))

pub(crate) scopes_of : &mut Program -> Reading -> Scopes
scopes_of program reading =
  mut walk = Scopes {
    frames = Vec::new (),
    found = Vec::new (),
    reading,
    fields = Vec::new (),
    mixed = Vec::new (),
    assigns = Vec::new (),
  }
  scope_items (&mut program.items) $ &mut walk
  walk

pub reassign : &mut Program -> Vec Unresolved
reassign program =
  | SHADOWING.get () =
    return Vec::new ()
  (scopes_of program Reading::Flip).mixed
```

The migrator gates a rewrite that removes 3.x shadows, `shadow_rename`, against the Rust the
file built to *before* #511, so the side before such a rewrite must be read with every `=`
binding, as 3.x read it. `ShadowReading` is that reading, entered for as long as it is held:
`reassign` does nothing under it. It is ambient rather than an argument for the reason the
emitter's tables are ([`migrate`](migrate.vlt.md)'s `transpile_admitting` cannot thread a
flag through the pipeline it calls), and thread-local so the suite's parallel tests do not see
each other's.

```voltaic
@derive Debug
pub data ShadowReading
  previous bool

pub ShadowReading::enter : Self
ShadowReading::enter = ShadowReading {
  previous = SHADOWING.replace true,
}

instance Drop ShadowReading
  drop : &mut Self -> ()
  drop it =
    SHADOWING.set it.previous
    ()

rust """
  thread_local! {{
      /// Whether `reassign` is held off, so every `=` binds as it did in 3.x.
      static SHADOWING: Cell<bool> = const {{ Cell::new(false) }};
  }}
"""
```

`typo_bindings` is the lint's question, asked of a copy so the program the lint is given
is not rewritten: each new name an inner `=` binds that nothing reads, with the outer name
it is two edits or fewer from and that name's binder.

```voltaic
pub typo_bindings : &Program -> Vec (Span, String, String, Span)
typo_bindings program =
  mut copy  = program.clone ()
  walk      = scopes_of (&mut copy) Reading::Typos
  mut found = Vec::new ()
  mut it = walk.found.into_iter ()
  loop
    Some shadow = it.next () else break
    | !shadow.uses.is_empty () || !shadow.shorthand.is_empty () =
      continue
    Some near = shadow.near else continue
    found.push (shadow.binder, shadow.name, near.0, near.1)
  found
```

`scope_items` walks the items as `shadows_among` does, remembering the last record so a
member that follows it knows its receiver's fields. `scope_fn` gives each clause a fresh
stack, its parameters and `where` bindings in the first frame, and walks a guarded clause's
rows each in that same frame, with the row's own pattern binders added and taken away again.

```voltaic
scope_items : &mut [Item] -> &mut Scopes -> ()
scope_items items walk =
  mut owner : Vec String = Vec::new ()
  mut it = items.iter_mut ()
  loop
    Some item = it.next () else break
    | item is Item::Data d     =
      owner := ((record_fields d).into_iter ().map (\field -> field.text)).collect ()
    | item is Item::Fn f       =
      fields =
        | f.member && receives f = owner.clone ()
        | _                      = Vec::new ()
      scope_fn f fields walk
    | item is Item::Instance i =
      mut it1 = i.members.iter_mut ()
      loop
        Some member = it1.next () else break
        | member is ClassMember::Method f = scope_fn f (Vec::new ()) walk
      ()
    | item is Item::Class c    =
      mut it1 = c.members.iter_mut ()
      loop
        Some member = it1.next () else break
        | member is ClassMember::Method f = scope_fn f (Vec::new ()) walk
      ()
    | item is Item::Test t     =
      saved = std::mem::take $ &mut walk.frames
      walk.frames.push (Vec::new ())
      scope_stmts (&mut t.body.stmts) walk
      walk.frames := saved
    | item is Item::Const c    =
      saved = std::mem::take $ &mut walk.frames
      walk.frames.push (Vec::new ())
      scope_expr (&mut c.value) walk
      walk.frames := saved
    | item is Item::Module m   =
      | &mut m.items is Some nested = scope_items nested walk
      ()
    | _                        = ()
  ()

scope_fn : &mut FnDecl -> Vec String -> &mut Scopes -> ()
scope_fn f fields walk =
  saved_fields = std::mem::replace (&mut walk.fields) fields
  mut it = f.clauses.iter_mut ()
  loop
    Some clause = it.next () else break
    saved = std::mem::take $ &mut walk.frames
    walk.frames.push (Vec::new ())
    mut it1 = clause.patterns.iter ()
    loop
      Some p = it1.next () else break
      bind_pattern p walk
    scope_stmts (&mut clause.wheres) walk
    | &mut clause.body is ClauseBody::Plain block  = scope_stmts (&mut block.stmts) walk
    | &mut clause.body is ClauseBody::Guarded rows =
      mut it1 = rows.iter_mut ()
      loop
        Some row = it1.next () else break
        kept = walk.frames.last ().map_or 0 (\frame -> frame.len ())
        | &mut row.condition is Some condition = scope_condition condition walk
        scope_stmts (&mut row.body.stmts) walk
        | walk.frames.last_mut () is Some frame = frame.truncate kept
      ()
    walk.frames := saved
  walk.fields := saved_fields
  ()
```

A frame is pushed for every statement list, and for the body of whatever introduces
binders, which goes in the same frame as its binders. `bind` adds a name to the innermost
frame, `bind_pattern` every name a pattern binds, and `lookup` finds the latest binding of
a name, innermost frame first, with the frame's depth.

```voltaic
scope_block : &mut Block -> &mut Scopes -> ()
scope_block body walk =
  walk.frames.push (Vec::new ())
  scope_stmts (&mut body.stmts) walk
  _ = walk.frames.pop ()
  ()

scope_body : &mut Expr -> &mut Scopes -> ()
scope_body body walk =
  | body is Expr::Block { body = inner, .. } or Expr::Do { body = inner, .. } = scope_stmts (&mut inner.stmts) walk
  | _                                                                         = scope_expr body walk
  ()

bind : &mut Scopes -> &str -> Option usize -> Span -> ()
bind walk name id at =
  | walk.frames.last_mut () is Some frame = frame.push (name.to_string (), id, at)
  ()

bind_pattern : &Pattern -> &mut Scopes -> ()
bind_pattern p walk =
  sites = RefCell::new $ Vec::new ()
  pattern_sites p "binder" $ &sites
  mut it = sites.into_inner ().into_iter ()
  loop
    Some site = it.next () else break
    bind walk (&site.0) None site.1
  ()

lookup : &Scopes -> &str -> Option (usize, Option usize, Span)
lookup walk name =
  mut depth = walk.frames.len ()
  loop
    | depth == 0 =
      return None
    depth -= 1
    Some held = walk.frames[depth].iter ().rev ().find (\entry -> entry.0 == name) else continue
    return Some (depth, held.1, held.2)

is_outer : &Scopes -> &str -> usize -> bool
is_outer walk name top = (lookup walk name).is_some_and (\held -> held.0 < top)
```

`scope_stmts` walks a statement list in the innermost frame. A binding's value and `else`
block are read before its names are in scope, and `scope_binding` then decides what the
binding is.

```voltaic
scope_stmts : &mut [Stmt] -> &mut Scopes -> ()
scope_stmts stmts walk =
  mut it = stmts.iter_mut ()
  loop
    Some stmt = it.next () else break
    | &mut stmt.expr is Expr::Binding b =
      scope_expr (&mut b.value) walk
      | &mut b.r#otherwise is Some block = scope_block block walk
      ()
    | _                                 = ()
    replaced =
      | &stmt.expr is Expr::Binding b = scope_binding (b.as_ref ()) walk
      | _                             =
        scope_expr (&mut stmt.expr) walk
        None
    | replaced is Some assign =
      stmt.expr := assign
    ()
  ()
```

`scope_binding` reads one binding against the frames. A name is *outer* when its latest
binding is in an enclosing frame. Under `Shadows` a binding of a shape that can assign is
a shadow when one of its names is outer, or rebinds at the same depth a name that was
itself a shadow, since renaming the first and not the second would leave the second
assigning; a shadow whose own outer binding was a shadow is `nested`, because both would
take the same new name. Under `Flip` and `Typos` the binding becomes an assignment when its
names are all outer, or it is a bare field of the receiver, and `VLT0303` when they are
mixed; anything else binds, and under `Typos` a new bare name bound in an inner frame is
kept with its nearest outer neighbour.

```voltaic
scope_binding : &Binding -> &mut Scopes -> Option Expr
scope_binding b walk =
  top     = walk.frames.len ().saturating_sub 1
  names   = assignable b
  written = names.is_some () && b.ty.is_none () && b.r#otherwise.is_none ()
  | !written =
    bind_pattern (&b.pattern) walk
    return None
  targets = names.unwrap_or_default ()
  | walk.reading == Reading::Shadows =
    mut it = targets.into_iter ()
    loop
      Some target = it.next () else break
      found = lookup walk $ &target.text
      outer = found.is_some_and (\held -> held.0 < top)
      again = found.is_some_and (\held -> held.0 == top && held.1.is_some ())
      | !outer && !again =
        bind walk (&target.text) None target.span
        continue
      id = walk.found.len ()
      walk.found.push (Shadow {
        name = target.text.clone (),
        binder = target.span,
        uses = Vec::new (),
        shorthand = Vec::new (),
        nested = outer && found.is_some_and (\held -> held.1.is_some ()),
        near = None,
      })
      bind walk (&target.text) (Some id) target.span
    return None
  | b.is_mut                         =
    bind_pattern (&b.pattern) walk
    return None
  outer = (targets.iter ().filter (\target -> is_outer walk (&target.text) top)).count ()
  | outer > 0 && outer == targets.len ()                                                                           =
    return Some $ assignment b
  | outer > 0                                                                                                      =
    walk.mixed.push (mixed_pattern b walk)
    bind_pattern (&b.pattern) walk
    return None
  | &b.pattern is Pattern::Binding name && walk.fields.contains (&name.text) && lookup walk (&name.text) is None   =
    return Some $ field_assignment b name
  | walk.reading == Reading::Typos && top > 0 && &b.pattern is Pattern::Binding name && !name.text.starts_with '_' =
    id = walk.found.len ()
    walk.found.push (Shadow {
      name = name.text.clone (),
      binder = name.span,
      uses = Vec::new (),
      shorthand = Vec::new (),
      nested = false,
      near = neighbour walk (&name.text) top,
    })
    bind walk (&name.text) (Some id) name.span
    return None
  bind_pattern (&b.pattern) walk
  None
```

`assignable` lists the names of a pattern that can assign: a bare name, or a tuple of bare
names and `_`, and none for `_` alone, which already discards. A name the parser generated,
`__vlt_with` for a nested `with` among them, is its own binding at every depth and is never
an assignment. `assignment` writes
the binding as the `Assign` `:=` parses to, a tuple target as a tuple of names;
`field_assignment` writes the receiver's field, spelled as the parser spells a bare field
read. `mixed_pattern` is `VLT0303`'s refusal.

```voltaic
assignable : &Binding -> Option (Vec Ident)
assignable b =
  | &b.pattern is Pattern::Binding name && name.text.starts_with "__vlt_"                                                  = None
  | &b.pattern is Pattern::Binding name                                                                                    = Some $ vec! \-> name.clone ()
  | &b.pattern is Pattern::Tuple { items, .. } && items.iter ().all (\p -> p is Pattern::Binding _ or Pattern::Wildcard _) =
    names : Vec Ident = (items.iter ().filter_map (\p -> own_binder p)).cloned ().collect ()
    | names.is_empty () || names.iter ().any (\name -> name.text.starts_with "__vlt_") = None
    | _                                                                                = Some names
  | _                                                                                                                      = None

assignment : &Binding -> Expr
assignment b =
  target =
    | &b.pattern is Pattern::Binding name          = Expr::Ident $ name.clone ()
    | &b.pattern is Pattern::Tuple { items, span } = Expr::Tuple {
      items = (items.iter ().map tuple_target).collect (),
      span = *span,
    }
    | _                                            = Expr::Unit {
      span = b.span,
    }
  Expr::Assign {
    target = Box::new target,
    op = None,
    value = Box::new $ b.value.clone (),
    span = b.span,
  }

tuple_target : &Pattern -> Expr
tuple_target (Pattern::Binding name) = Expr::Ident $ name.clone ()
tuple_target p = Expr::Ident (Ident {
  text = "_".to_string (),
  span = p.span (),
})

field_assignment : &Binding -> &Ident -> Expr
field_assignment b name =
  receiver = Ident {
    text = "self".to_string (),
    span = name.span,
  }
  Expr::Assign {
    target = Box::new (Expr::Field {
      recv = Box::new $ Expr::Ident receiver,
      name = name.clone (),
      span = name.span,
    }),
    op = None,
    value = Box::new $ b.value.clone (),
    span = b.span,
  }

mixed_pattern : &Binding -> &Scopes -> Unresolved
mixed_pattern b walk =
  top = walk.frames.len ().saturating_sub 1
  targets = (assignable b).unwrap_or_default ()
  outer : Vec String = ((targets.iter ().filter (\target -> is_outer walk (&target.text) top)).map (\target -> format! \-> "`{target.text}`")).collect ()
  fresh : Vec String = ((targets.iter ().filter (\target -> !(is_outer walk (&target.text) top))).map (\target -> format! \-> "`{target.text}`")).collect ()
  shown_outer = outer.join ", "
  shown_fresh = fresh.join ", "
  Unresolved {
    name = format! \-> "bind {shown_fresh} on its own line, or rename {shown_outer} (#511)",
    shown = format! \-> "this pattern assigns {shown_outer}, which is bound outside, and binds {shown_fresh}, which is new",
    span = b.pattern.span (),
    code = Code::MixedPatternAssignment,
    related = Vec::new (),
  }
```

`neighbour` finds, for `VLT1008`, the closest name bound in an enclosing frame within two
edits of a new one, and `edits` is the edit distance it measures with.

```voltaic
neighbour : &Scopes -> &str -> usize -> Option (String, Span)
neighbour walk name top =
  mut best : Option (usize, String, Span) = None
  mut depth = 0
  loop
    | depth >= top =
      break
    mut it = walk.frames[depth].iter ()
    loop
      Some entry = it.next () else break
      apart = edits name $ &entry.0
      | apart == 0 || apart > 2                             =
        continue
      | best.as_ref ().is_none_or (\held -> apart < held.0) =
        best := Some (apart, entry.0.clone (), entry.2)
    depth += 1
  best.map (\held -> (held.1, held.2))

pub(crate) edits : &str -> &str -> usize
edits a b =
  left : Vec char = a.chars ().collect ()
  right : Vec char = b.chars ().collect ()
  mut row : Vec usize = (0..right.len () + 1).collect ()
  mut i = 0
  loop
    | i >= left.len () =
      break
    mut previous = row[0]
    row[0] := i + 1
    mut j = 0
    loop
      | j >= right.len () =
        break
      held = row[j + 1]
      cost =
        | left[i] == right[j] = 0
        | _                   = 1
      row[j + 1] := ((held + 1).min (row[j] + 1)).min (previous + cost)
      previous := held
      j += 1
    i += 1
  row[right.len ()]
```

`scope_expr` walks one expression. A use of a name is recorded against the shadow it
resolves to, and a record shorthand `S { x }` is a use spelled as a field. The forms that
introduce binders push a frame for the body they guard; a local function starts a fresh
stack; everything else is walked child by child.

The parser reads a bare field name in a member as the receiver's field unless the member
binds that name, and a `count = count + 1` read as a 3.x binding is such a binder. Once
the 4.0 reading makes it an assignment to the field, `field_read` gives every bare use of
the name that no frame binds the field read the parser would have written. The parser also
writes a pattern row whose body is one `:=` as that assignment alone, `Some x => n = x,`,
where a one-binding body stays a block; `collapsed` does the same for a body the 4.0 reading
has just made an assignment, so `n = x` builds to the Rust `n := x` did.

```voltaic
field_read : &Scopes -> &Expr -> Option Expr
field_read walk e =
  | walk.reading == Reading::Shadows =
    return None
  Expr::Ident name = e else return None
  | name.text == "self" || !walk.fields.contains (&name.text) || (lookup walk $ &name.text).is_some () =
    return None
  Some (Expr::Field {
    recv = Box::new $ Expr::Ident (Ident {
      text = "self".to_string (),
      span = name.span,
    }),
    name = name.clone (),
    span = name.span,
  })

collapsed : &Expr -> Option Expr
collapsed body =
  Expr::Block {
    label = None,
    body = block,
    ..
  } = body else return None
  [only] = block.stmts.as_slice () else return None
  | only.leading.is_empty () && only.expr is Expr::Assign { .. } = Some $ only.expr.clone ()
  | _                                                            = None

scope_use : &mut Scopes -> &Ident -> bool -> ()
scope_use walk name shorthand =
  Some held = lookup walk $ &name.text else return ()
  Some id = held.1 else return ()
  | shorthand = walk.found[id].shorthand.push name.span
  | _         = walk.found[id].uses.push name.span
  ()

scope_condition : &mut Condition -> &mut Scopes -> ()
scope_condition condition walk =
  mut it = condition.operands.iter_mut ()
  loop
    Some operand = it.next () else break
    | operand is ConditionOperand::Expr e                          = scope_expr e walk
    | operand is ConditionOperand::Pattern { pattern, source, .. } =
      scope_expr source walk
      bind_pattern pattern walk
  ()

scope_exprs : &mut [Expr] -> &mut Scopes -> ()
scope_exprs exprs walk =
  mut it = exprs.iter_mut ()
  loop
    Some e = it.next () else break
    scope_expr e walk
  ()

scope_expr : &mut Expr -> &mut Scopes -> ()
scope_expr e walk =
  | field_read walk e is Some read =
    *e := read
    return ()

  | e is Expr::Ident name                                                                                                                                                                                               = scope_use walk name false
  | e is Expr::Lambda { params, body, .. }                                                                                                                                                                              =
    walk.frames.push (Vec::new ())
    mut it = params.iter ()
    loop
      Some p = it.next () else break
      bind walk (&p.name.text) None p.name.span
    scope_body body walk
    _ = walk.frames.pop ()
  | e is Expr::Case { scrutinee, arms, .. }                                                                                                                                                                             =
    scope_expr scrutinee walk
    mut it = arms.iter_mut ()
    loop
      Some arm = it.next () else break
      walk.frames.push (Vec::new ())
      bind_pattern (&arm.pattern) walk
      | &mut arm.r#guard is Some condition = scope_condition condition walk
      scope_body (&mut arm.body) walk
      | walk.reading != Reading::Shadows && collapsed (&arm.body) is Some only =
        arm.body := only
      _ = walk.frames.pop ()
    ()
  | e is Expr::Ladder { rows, .. }                                                                                                                                                                                      =
    mut it = rows.iter_mut ()
    loop
      Some row = it.next () else break
      walk.frames.push (Vec::new ())
      | &mut row.condition is Some condition = scope_condition condition walk
      scope_stmts (&mut row.body.stmts) walk
      _ = walk.frames.pop ()
    ()
  | e is Expr::If { condition, then_block, r#otherwise, .. }                                                                                                                                                            =
    walk.frames.push (Vec::new ())
    scope_condition condition walk
    scope_stmts (&mut then_block.stmts) walk
    _ = walk.frames.pop ()
    | r#otherwise is Some block = scope_block block walk
    ()
  | e is Expr::For { binder, source, body, cursor, .. }                                                                                                                                                                 =
    scope_expr source walk
    walk.frames.push (Vec::new ())
    bind walk (&binder.text) None binder.span
    scope_stmts (&mut body.stmts) walk
    _ = walk.frames.pop ()
    | cursor is Some held = bind walk (&held.text) None held.span
    ()
  | e is Expr::Comprehension { element, qualifiers, .. }                                                                                                                                                                =
    walk.frames.push (Vec::new ())
    mut it = qualifiers.iter_mut ()
    loop
      Some q = it.next () else break
      | q is Qualifier::Draw { pattern, source } =
        scope_expr source walk
        bind_pattern pattern walk
      | q is Qualifier::Guard g                  = scope_expr g walk
    scope_expr element walk
    _ = walk.frames.pop ()
  | e is Expr::Loop { body, .. } or Expr::Do { body, .. } or Expr::Block { body, .. } or Expr::AsyncBlock { body, .. } or Expr::UnsafeBlock { body, .. } or Expr::TryBlock { body, .. } or Expr::BindBlock { body, .. } = scope_block body walk
  | e is Expr::Item { item, .. }                                                                                                                                                                                        =
    saved = std::mem::take $ &mut walk.frames
    | item.as_mut () is Item::Fn f = scope_fn f (Vec::new ()) walk
    walk.frames := saved
  | e is Expr::Draw { name, value, .. }                                                                                                                                                                                 =
    scope_expr value walk
    bind walk (&name.text) None name.span
  | e is Expr::Await { pattern, value, .. }                                                                                                                                                                             =
    scope_expr value walk
    | pattern is Some p = bind_pattern p walk
    ()
  | e is Expr::Binding b                                                                                                                                                                                                =
    scope_expr (&mut b.value) walk
    | &mut b.r#otherwise is Some block = scope_block block walk
    bind_pattern (&b.pattern) walk
  | e is Expr::Record { head, fields, base, .. }                                                                                                                                                                        =
    scope_expr head walk
    mut it = fields.iter_mut ()
    loop
      Some field = it.next () else break
      | &mut field.value is Some value = scope_expr value walk
      | field.value.is_none ()         = scope_use walk (&field.name) true
    | base is Some spread = scope_expr spread walk
    ()
  | _                                                                                                                                                                                                                   = scope_children e walk
  ()

scope_children : &mut Expr -> &mut Scopes -> ()
scope_children e walk =
  | e is Expr::Call { callee, args, .. }                                                                                                                                                                                                                                                                                                 =
    scope_expr callee walk
    scope_exprs args walk
  | e is Expr::Dot { recv, args, .. }                                                                                                                                                                                                                                                                                                    =
    scope_expr recv walk
    scope_exprs args walk
  | e is Expr::Field { recv, .. } or Expr::Paren { inner = recv, .. } or Expr::Is { inner = recv, .. } or Expr::Ascribe { inner = recv, .. } or Expr::Cast { inner = recv, .. } or Expr::ModeAscribe { inner = recv, .. } or Expr::Try { inner = recv, .. } or Expr::Unary { operand = recv, .. } or Expr::Quantity { value = recv, .. } = scope_expr recv walk
  | e is Expr::Index { recv, index, .. }                                                                                                                                                                                                                                                                                                 =
    scope_expr recv walk
    scope_expr index walk
  | e is Expr::Binary { lhs, rhs, .. } or Expr::UserBinary { lhs, rhs, .. }                                                                                                                                                                                                                                                              =
    scope_expr lhs walk
    scope_expr rhs walk
  | e is Expr::Over { function, place, .. }                                                                                                                                                                                                                                                                                              =
    scope_expr function walk
    scope_expr place walk
  | e is Expr::Assign { target, op = None, value, .. }                                                                                                                                                                                                                                                                                   =
    walk.assigns.push (placement walk target)
    scope_expr target walk
    scope_expr value walk
  | e is Expr::Assign { target, value, .. }                                                                                                                                                                                                                                                                                              =
    scope_expr target walk
    scope_expr value walk
  | e is Expr::ArrayRepeat { value, count, .. }                                                                                                                                                                                                                                                                                          =
    scope_expr value walk
    scope_expr count walk
  | e is Expr::Tuple { items, .. } or Expr::List { items, .. } or Expr::MacroCall { args = items, .. }                                                                                                                                                                                                                                   = scope_exprs items walk
  | e is Expr::StrInterp { parts, .. }                                                                                                                                                                                                                                                                                                   =
    mut it = parts.iter_mut ()
    loop
      Some part = it.next () else break
      | part is StrInterpPart::Interp { expr, .. } = scope_expr expr walk
    ()
  | e is Expr::BinaryBuild { fields, tail, .. }                                                                                                                                                                                                                                                                                          =
    mut it = fields.iter_mut ()
    loop
      Some field = it.next () else break
      scope_expr (&mut field.value) walk
    | tail is Some rest = scope_expr rest walk
    ()
  | e is Expr::Section { section, .. }                                                                                                                                                                                                                                                                                                   =
    | section is Section::Right { operand, .. } or Section::Left { operand, .. } = scope_expr operand walk
    ()
  | e is Expr::Return { value, .. } or Expr::Break { value, .. }                                                                                                                                                                                                                                                                         =
    | value is Some v = scope_expr v walk
    ()
  | _                                                                                                                                                                                                                                                                                                                                    = ()
  ()
```

`placement` sorts the target of a plain `:=` for [`reassign`](migrate4/reassign.vlt.md),
the rewrite that respells it `=`: a place, `_`, a name bound in an enclosing frame, one
bound at the same depth, a field of the receiver, or a name bound nowhere. Only the
same-depth name and the unbound one read differently once spelled `=`, and a tuple of names
is sorted by the worst of them.

```voltaic
placement : &Scopes -> &Expr -> (Span, &'static str)
placement walk target =
  top = walk.frames.len ().saturating_sub 1
  | target is Expr::Tuple { items, span } =
    worst = (items.iter ().map (\item -> (placement walk item).1)).find (\kind -> *kind == "same depth" || *kind == "unbound")
    return (*span, worst.unwrap_or "outer")
  Expr::Ident name = target else return (target.span (), "place")
  found = lookup walk $ &name.text
  | name.text == "_"                          = (name.span, "discard")
  | found.is_some_and (\held -> held.0 < top) = (name.span, "outer")
  | found.is_some ()                          = (name.span, "same depth")
  | walk.fields.contains (&name.text)         = (name.span, "field")
  | _                                         = (name.span, "unbound")
```
