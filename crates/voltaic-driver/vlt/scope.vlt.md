# Names bound in a body, with their extent

A specialised copy of a function must not rename a use of something the body itself
binds. `bound_in` answers the question that takes: for an item, every name bound
inside it together with the span over which the binding is in scope.
[`specialise`](specialise.vlt.md) is the caller.

`bound_in` handles each kind of item, and `bound_in_fn` one function.

```voltaic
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
