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
