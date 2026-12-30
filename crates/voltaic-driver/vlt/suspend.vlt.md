# Suspending a resumable `do`

An operation of a class with no parameters, called inside a resumable `do`, suspends
the machine: the state stores the request, and the caller later passes the answer to
`resume`. This module recognises the operations, rewrites their calls, and generates
`resume` and `pending`. [doc 125, Resumable Do](<../../../docs/125 - 127 - Resumable Do.md>) is the design.

An `Operation` is a member that can suspend: its name, the type of its request and the
type of its answer. A `Suspension` is one call of it at a span, and `Prepared` gathers
what the preparation found: checkpoints, suspensions and uses of `resume`.

```voltaic
import voltaic_ast.{Block, CaseArm, ClassMember, ClauseBody, Expr, FnDecl, Ident, InlineRust, Item, Param, Pattern, Program, RecordPatternField, Span, Stmt, TypeExpr}
import voltaic_diag.Code

import crate.annotate.Unresolved
import crate.visit.Pass

pub RESUME : &str = "resume"
pub PENDING : &str = "pending"
pub REQUEST : &str = "__vlt_request"
pub ANSWER : &str = "__vlt_answer"
pub WAITING : &str = "__vlt_state"

@derive Debug Clone PartialEq Eq
pub data Operation
  pub name    String
  pub request (Option String)
  pub answer  String

@derive Debug Clone PartialEq Eq
pub data Suspension
  pub span      Span
  pub operation String
  pub request   (Option String)
  pub answer    String

@derive Debug Clone PartialEq Eq Default
pub data Prepared
  pub checkpoints (Vec Span)
  pub suspensions (Vec Suspension)
  pub resumes     (Vec Span)
```

`operations` lists them: methods of parameterless classes that take `&self` or
`&mut self` and at most one further argument, and whose name no free function takes.

```voltaic
pub(crate) operations : &Program -> Vec Operation
operations program =
  taken : Vec String = Vec.new!
  each = program.items.iter!
  loop
    Some item = each.next! else break
    | item is Item.Fn f and f.owner.is_none! and not f.member = taken.push f.name.text.clone!
    | _                                                       = ()
  found = Vec.new!
  each = program.items.iter!
  loop
    Some item = each.next! else break
    | item is Item.Class c =
      | not c.params.is_empty! = ()
      | _                      =
        members = c.members.iter!
        loop
          Some member = members.next! else break
          | member is ClassMember.Method f and f.sig.params.first! is Some first =
            | first.ty.is_some! or first.name.text != "&self" and first.name.text != "&mut self" or taken.contains (&f.name.text) = ()
            | _                                                                                                                   =
              request =
                | f.sig.params.len! == 2 = f.sig.params[1].ty.as_ref!.map (t -> t.text.clone!)
                | _                      = None
              found.push (Operation
                name: f.name.text.clone!
                request: request
                answer: f.sig.ret.as_ref!.map_or "()".to_string! (t -> t.text.clone!))
  found
```

`suspended` rewrites a row that calls an operation into a suspension and records it.

```voltaic
pub(crate) suspended : Expr -> Span -> &[Operation] -> &mut Prepared -> Expr
suspended row at operations ready = 'done
  | &row is Expr.Binding bound =
    | &bound.pattern is Pattern.Binding _ =
      Expr::Call {
        callee,
        args,
        ..
      } = &bound.value else break 'done row
      | callee.as_ref! is Expr.Ident id =
        | operations.iter!.find (o -> o.name == id.text) is Some operation =
          admitted = args.len! == 1 and operation.request.is_some!
          request =
            | admitted = operation.request.clone!
            | _        = None
          ready.suspensions.push (Suspension
            span: at
            operation: operation.name.clone!
            request: request
            answer: operation.answer.clone!)
          | not admitted = row
          | _            =
            answer  = TypeExpr text: operation.answer.clone! span: at
            mut out = bound.as_ref!.clone!
            out.ty = Some $ answer.clone!
            out.value = Expr.Cast
              inner: Box.new $ args[0].clone!
              ty: answer
              span: at
            Expr.Binding $ Box.new out
        | _                                                                = row
      | _                               = row
    | _                                   = row
  | _                          = row
```

`paused` finds the suspension a statement belongs to. `request_row` and `answer_row`
build the two statements around a suspension: storing the request, and binding the
answer when the machine continues.

```voltaic
pub(crate) suspends : &ClassMember -> &[Suspension] -> bool
suspends (ClassMember.Method f) suspensions = suspensions.iter!.any (s -> s.operation == f.name.text)
suspends _ _ = false

pub(crate) paused : &'a [Suspension] -> &Stmt -> Option (&'a Suspension)
paused suspensions stmt =
  | &stmt.expr is Expr.Binding bound = suspensions.iter!.find (s -> s.span == bound.span)
  | _                                = None

named : &str -> Span -> Ident
named text span = Ident text: text.to_string! span: span

pub(crate) request_row : &Stmt -> Stmt
request_row stmt =
  out = stmt.clone!
  | &mut out.expr is Expr.Binding bound =
    bound.pattern = Pattern.Binding $ named REQUEST stmt.span
    bound.ty = None
    | bound.value.clone! is Expr.Cast { inner, .. } =
      bound.value = *inner
  out

pub(crate) answer_row : &Stmt -> Stmt
answer_row stmt =
  out = stmt.clone!
  out.leading = Vec.new!
  out.trailing = None
  | &mut out.expr is Expr.Binding bound =
    bound.value = Expr.Ident $ named ANSWER stmt.span
  out
```

`keep` is the `step` arm that leaves a waiting state alone.

```voltaic
pub(crate) kinds : &[Suspension] -> Span -> Vec (&Suspension)
kinds suspensions within =
  found : Vec (&Suspension) = Vec.new!
  each = suspensions.iter!
  loop
    Some one = each.next! else break
    outside = one.span.0 < within.0 or within.1 < one.span.1
    | outside or found.iter!.any (f -> f.request == one.request and f.answer == one.answer) = ()
    | _                                                                                     = found.push one
  found

pub(crate) keep : Span -> CaseArm
keep at = CaseArm
  pattern: Pattern.Binding $ named WAITING at
  ty: None
  r#guard: None
  body: Expr.Ident $ named WAITING at
  span: at
  leading: Vec.new!
  trailing: None
```

`resumption` generates `resume`, which takes an answer and moves a waiting state on,
and `pending` generates the function that returns the request a waiting state holds.

```voltaic
pub(crate) resumption : &FnDecl -> &[(String, Vec String, Block)] -> &str -> FnDecl
resumption step waiting answer =
  at  = step.span
  out = step.clone!
  out.name.text = RESUME.to_string!
  out.sig.params.push (Param name: (named ANSWER at) ty: (Some (TypeExpr text: answer.to_string! span: at)) span: at)
  arms : Vec CaseArm = Vec.new!
  each = waiting.iter!
  loop
    Some state = each.next! else break
    fields = ((state.1.iter!.filter (n -> n.as_str! != REQUEST)).map (n -> RecordPatternField name: (named n at) pattern: None)).collect!
    arms.push (CaseArm
      pattern: Pattern.Record path: state.0.clone! fields: fields rest: true span: at
      ty: None
      r#guard: None
      body: Expr.Block label: None body: state.2.clone! span: at
      span: at
      leading: Vec.new!
      trailing: None)
  arms.push (keep at)
  out.clauses[0].patterns.push (Pattern.Binding $ named ANSWER at)
  out.clauses[0].body = ClauseBody.Plain (Block
    stmts: vec (Stmt
      expr: Expr.Case scrutinee: (Box.new $ Expr.Ident $ named "self" at) arms: arms span: at
      span: at
      leading: Vec.new!
      trailing: None)
    span: at)
  out

pub(crate) pending : &str -> &[(String, Vec String, Block)] -> &str -> Span -> Item
pending owner waiting request at =
  paths : Vec String = (waiting.iter!.map (w -> format "{w.0} {{ {REQUEST}, .. }}")).collect!
  Item.InlineRust (InlineRust
    code: format "impl {owner} {{\n    pub fn {PENDING}(&self) -> Option<&{request}> {{\n        match self {{\n            {(.join " | " paths)} => Some({REQUEST}),\n            _ => None,\n        }}\n    }}\n}}"
    span: at
    leading: Vec.new!)
```

`keyword` finds every use of `resume` in the program.

```voltaic
named_resume : &Item -> bool
named_resume (Item.Fn f) = f.name.text == RESUME and f.owner.is_none!
named_resume _           = false

pub(crate) keyword : &mut Program -> Vec Span
keyword program =
  | program.items.iter!.any named_resume = Vec.new!
  | _                                    =
    sites = RefCell.new $ Vec.new!
    crate.visit.rewrite_program program (Pass.Resume $ &sites)
    sites.into_inner!
```

The hooks behind it and behind the next check.

```voltaic
pub(crate) resume_site : &mut Expr -> &RefCell (Vec Span) -> ()
resume_site e sites = 'done
  Expr::Call {
    callee,
    args,
    span,
    ..
  } = &*e else break 'done ()
  | callee.as_ref! is Expr.Ident id =
    | id.text != RESUME or args.len! != 2 = ()
    | _                                   =
      sites.borrow_mut!.push (*span)
      lowered = Expr.Dot {
        recv = Box.new $ args[0].clone!,
        name = id.clone!,
        args = vec $ args[1].clone!,
        span = *span,
      }
      *e = lowered
      ()
    ()
  | _                               = ()

pub(crate) resumed_site : &mut Expr -> &RefCell (Vec (String, Span)) -> ()
resumed_site e found = 'done
  Expr::Dot {
    recv,
    name,
    span,
    ..
  } = &*e else break 'done ()
  | recv.as_ref! is Expr.Ident id =
    | name.text == RESUME = found.borrow_mut!.push (id.text.clone!, *span)
    ()
  | _                             = ()
```

A stored state can be resumed once. `double_resumes` follows each state value through
a body and refuses a second `resume` of the same value on one path; `spent_block` and
`spent_expr` carry the set of spent names through the control flow.

```voltaic
pub(crate) double_resumes : &Program -> &[Span] -> Vec Unresolved
double_resumes program sites =
  mut open = Vec.new!
  | sites.is_empty! = open
  | _               =
    each = program.items.iter!
    loop
      Some item = each.next! else break
      | item is Item.Fn f =
        clauses = f.clauses.iter!
        loop
          Some clause = clauses.next! else break
          | &clause.body is ClauseBody.Plain block =
            _ = spent_block block Vec.new! sites $ open
    open

merge : &mut Vec (String, Span) -> Vec (String, Span) -> ()
merge into more =
  each = more.into_iter!
  loop
    Some one = each.next! else break
    | not into.iter!.any (s -> s.0 == one.0) = into.push one

spent_block : &Block -> Vec (String, Span) -> &[Span] -> &mut Vec Unresolved -> Vec (String, Span)
spent_block block before sites open =
  spent = before
  each = block.stmts.iter!
  loop
    Some stmt = each.next! else break
    spent = spent_expr (&stmt.expr) spent sites open
  spent

spent_expr : &Expr -> Vec (String, Span) -> &[Span] -> &mut Vec Unresolved -> Vec (String, Span)
spent_expr e before sites open = 'done
  | e is Expr.Binding bound                              =
    spent = spent_expr (&bound.value) before sites open
    names = bound.pattern.binders!
    spent.retain (s -> not names.contains (&s.0))
    break 'done spent
  | e is Expr.Assign { target, value, .. }               =
    spent = spent_expr value before sites open
    | target.as_ref! is Expr.Ident id = spent.retain (s -> s.0 != id.text)
    break 'done spent
  | e is Expr.Block { body, .. }                         =
    break 'done spent_block body before sites open
  | e is Expr.For { body, .. } or Expr.Loop { body, .. } =
    once = spent_block body before sites open
    break 'done spent_block body once sites open
  | e is Expr.If { then_block, r#otherwise, .. }         =
    mut spent = spent_block then_block before.clone! sites open
    | r#otherwise is Some other = merge spent $ spent_block other before.clone! sites open
    merge spent before
    break 'done spent
  | e is Expr.Ladder { rows, .. }                        =
    spent = before.clone!
    each = rows.iter!
    loop
      Some one = each.next! else break
      merge (&mut spent) $ spent_block (&one.body) before.clone! sites open
    break 'done spent
  | e is Expr.Case { arms, .. }                          =
    spent = before.clone!
    each = arms.iter!
    loop
      Some arm = each.next! else break
      merge (&mut spent) $ spent_expr (&arm.body) before.clone! sites open
    break 'done spent
  | _                                                    = ()
  found = RefCell.new $ Vec.new!
  copy  = e.clone!
  crate.visit.rewrite_expr (&mut copy) (Pass.Resumed $ &found)
  spent = before
  each = found.into_inner!.into_iter!
  loop
    Some site = each.next! else break
    | not sites.contains (&site.1)                        = ()
    | spent.iter!.find (s -> s.0 == site.0) is Some first =
      | not open.iter!.any (o -> o.span == site.1) = open.push (Unresolved
        name: site.0.clone!
        shown: format "`{site.0}` is resumed a second time, and a suspended frame is resumed exactly once: a second `resume` would need a copy of the frame, which is an implicit clone, so multi-shot handlers stay declined (`docs/DECLINED.md`, *Effect handlers (resumable), multi-shot*)"
        span: site.1
        code: Code.DoubleResume
        related: vec (first.1, "the first `resume` consumed the frame here".to_string!))
      ()
    | _                                                   = spent.push site
  spent
```
