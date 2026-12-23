# Suspending a resumable `do`

An operation of a class with no parameters, called inside a resumable `do`, suspends
the machine: the state stores the request, and the caller later passes the answer to
`resume`. This module recognises the operations, rewrites their calls, and generates
`resume` and `pending`. [doc 125, Resumable Do](<../../../docs/125 - 127 - Resumable Do.md>) is the design.

An `Operation` is a member that can suspend: its name, the type of its request and the
type of its answer. A `Suspension` is one call of it at a span, and `Prepared` gathers
what the preparation found: checkpoints, suspensions and uses of `resume`.

```voltaic
import voltaic_ast::{Block, CaseArm, ClassMember, ClauseBody, Expr, FnDecl, Ident, InlineRust, Item, Param, Pattern, Program, RecordPatternField, Span, Stmt, TypeExpr}
import voltaic_diag::Code

import crate::annotate::Unresolved
import crate::visit::Pass

pub const RESUME : &str = "resume"
pub const PENDING : &str = "pending"
pub const REQUEST : &str = "__vlt_request"
pub const ANSWER : &str = "__vlt_answer"
pub const WAITING : &str = "__vlt_state"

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
  mut taken : Vec String = Vec::new ()
  mut each = program.items.iter ()
  loop
    Some item = each.next () else break
    | item is Item::Fn f && f.owner.is_none () && !f.member = taken.push (f.name.text.clone ())
    | _                                                     = ()
  mut found = Vec::new ()
  mut each = program.items.iter ()
  loop
    Some item = each.next () else break
    Item::Class c = item else continue
    | !c.params.is_empty () =
      continue
    mut members = c.members.iter ()
    loop
      Some member = members.next () else break
      ClassMember::Method f = member else continue
      Some first = f.sig.params.first () else continue
      | first.ty.is_some () || first.name.text != "&self" && first.name.text != "&mut self" || taken.contains (&f.name.text) =
        continue
      request =
        | f.sig.params.len () == 2 = f.sig.params[1].ty.as_ref ().map (\t -> t.text.clone ())
        | _                        = None
      found.push (Operation {
        name = f.name.text.clone (),
        request,
        answer = f.sig.ret.as_ref ().map_or ("()".to_string ()) (\t -> t.text.clone ()),
      })
  found
```

`suspended` rewrites a row that calls an operation into a suspension and records it.

```voltaic
pub(crate) suspended : Expr -> Span -> &[Operation] -> &mut Prepared -> Expr
suspended row at operations ready =
  Expr::Binding bound = &row else return row
  Pattern::Binding _ = &bound.pattern else return row
  Expr::Call {
    callee,
    args,
    ..
  } = &bound.value else return row
  Expr::Ident id = callee.as_ref () else return row
  Some operation = operations.iter ().find (\o -> o.name == id.text) else return row
  admitted = args.len () == 1 && operation.request.is_some ()
  request =
    | admitted = operation.request.clone ()
    | _        = None
  ready.suspensions.push (Suspension {
    span = at,
    operation = operation.name.clone (),
    request,
    answer = operation.answer.clone (),
  })
  | !admitted =
    return row
  answer = TypeExpr {
    text = operation.answer.clone (),
    span = at,
  }
  mut out = bound.as_ref ().clone ()
  out.ty := Some $ answer.clone ()
  out.value := Expr::Cast {
    inner = Box::new $ args[0].clone (),
    ty = answer,
    span = at,
  }
  Expr::Binding $ Box::new out
```

`paused` finds the suspension a statement belongs to. `request_row` and `answer_row`
build the two statements around a suspension: storing the request, and binding the
answer when the machine continues.

```voltaic
pub(crate) suspends : &ClassMember -> &[Suspension] -> bool
suspends (ClassMember::Method f) suspensions = suspensions.iter ().any (\s -> s.operation == f.name.text)
suspends _ _ = false

pub(crate) paused : &'a [Suspension] -> &Stmt -> Option (&'a Suspension)
paused suspensions stmt =
  Expr::Binding bound = &stmt.expr else return None
  suspensions.iter ().find (\s -> s.span == bound.span)

named : &str -> Span -> Ident
named text span = Ident {
  text = text.to_string (),
  span,
}

pub(crate) request_row : &Stmt -> Stmt
request_row stmt =
  mut out = stmt.clone ()
  | &mut out.expr is Expr::Binding bound =
    bound.pattern := Pattern::Binding $ named REQUEST stmt.span
    bound.ty := None
    | bound.value.clone () is Expr::Cast { inner, .. } = bound.value := *inner
  out

pub(crate) answer_row : &Stmt -> Stmt
answer_row stmt =
  mut out = stmt.clone ()
  out.leading := Vec::new ()
  out.trailing := None
  | &mut out.expr is Expr::Binding bound = bound.value := Expr::Ident $ named ANSWER stmt.span
  out
```

`keep` is the `step` arm that leaves a waiting state alone.

```voltaic
pub(crate) kinds : &[Suspension] -> Span -> Vec (&Suspension)
kinds suspensions within =
  mut found : Vec (&Suspension) = Vec::new ()
  mut each = suspensions.iter ()
  loop
    Some one = each.next () else break
    outside = one.span.0 < within.0 || within.1 < one.span.1
    | outside || found.iter ().any (\f -> f.request == one.request && f.answer == one.answer) =
      continue
    found.push one
  found

pub(crate) keep : Span -> CaseArm
keep at = CaseArm {
  pattern = Pattern::Binding $ named WAITING at,
  ty = None,
  r#guard = None,
  body = Expr::Ident $ named WAITING at,
  span = at,
  leading = Vec::new (),
  trailing = None,
}
```

`resumption` generates `resume`, which takes an answer and moves a waiting state on,
and `pending` generates the function that returns the request a waiting state holds.

```voltaic
pub(crate) resumption : &FnDecl -> &[(String, Vec String, Block)] -> &str -> FnDecl
resumption step waiting answer =
  at      = step.span
  mut out = step.clone ()
  out.name.text := RESUME.to_string ()
  out.sig.params.push (Param {
    name = named ANSWER at,
    ty = Some (TypeExpr {
      text = answer.to_string (),
      span = at,
    }),
    span = at,
  })
  mut arms : Vec CaseArm = Vec::new ()
  mut each = waiting.iter ()
  loop
    Some state = each.next () else break
    fields = ((state.1.iter ().filter (\n -> n.as_str () != REQUEST)).map (\n -> RecordPatternField {
      name = named n at,
      pattern = None,
    })).collect ()
    arms.push (CaseArm {
      pattern = Pattern::Record {
        path = state.0.clone (),
        fields,
        rest = true,
        span = at,
      },
      ty = None,
      r#guard = None,
      body = Expr::Block {
        label = None,
        body = state.2.clone (),
        span = at,
      },
      span = at,
      leading = Vec::new (),
      trailing = None,
    })
  arms.push (keep at)
  out.clauses[0].patterns.push (Pattern::Binding $ named ANSWER at)
  out.clauses[0].body := ClauseBody::Plain (Block {
    stmts = vec! \-> Stmt {
      expr = Expr::Case {
        scrutinee = Box::new $ Expr::Ident $ named "self" at,
        arms,
        span = at,
      },
      span = at,
      leading = Vec::new (),
      trailing = None,
    },
    span = at,
  })
  out

pub(crate) pending : &str -> &[(String, Vec String, Block)] -> &str -> Span -> Item
pending owner waiting request at =
  paths : Vec String = (waiting.iter ().map (\w -> format! \-> "{w.0} {{ {REQUEST}, .. }}")).collect ()
  Item::InlineRust (InlineRust {
    code = format! \-> "impl {owner} {{\n    pub fn {PENDING}(&self) -> Option<&{request}> {{\n        match self {{\n            {(.join " | " paths)} => Some({REQUEST}),\n            _ => None,\n        }}\n    }}\n}}",
    span = at,
    leading = Vec::new (),
  })
```

`keyword` finds every use of `resume` in the program.

```voltaic
named_resume : &Item -> bool
named_resume (Item::Fn f) = f.name.text == RESUME && f.owner.is_none ()
named_resume _            = false

pub(crate) keyword : &mut Program -> Vec Span
keyword program =
  | program.items.iter ().any named_resume =
    return Vec::new ()
  sites = RefCell::new $ Vec::new ()
  crate::visit::rewrite_program program (Pass::Resume $ &sites)
  sites.into_inner ()
```

The hooks behind it and behind the next check.

```voltaic
pub(crate) resume_site : &mut Expr -> &RefCell (Vec Span) -> ()
resume_site e sites =
  Expr::Call {
    callee,
    args,
    span,
    ..
  } = &*e else return ()
  Expr::Ident id = callee.as_ref () else return ()
  | id.text != RESUME || args.len () != 2 =
    return ()
  sites.borrow_mut ().push (*span)
  lowered = Expr::Dot {
    recv = Box::new $ args[0].clone (),
    name = id.clone (),
    args = vec! \-> args[1].clone (),
    span = *span,
  }
  *e := lowered
  ()

pub(crate) resumed_site : &mut Expr -> &RefCell (Vec (String, Span)) -> ()
resumed_site e found =
  Expr::Dot {
    recv,
    name,
    span,
    ..
  } = &*e else return ()
  Expr::Ident id = recv.as_ref () else return ()
  | name.text == RESUME = found.borrow_mut ().push (id.text.clone (), *span)
  ()
```

A stored state can be resumed once. `double_resumes` follows each state value through
a body and refuses a second `resume` of the same value on one path; `spent_block` and
`spent_expr` carry the set of spent names through the control flow.

```voltaic
pub(crate) double_resumes : &Program -> &[Span] -> Vec Unresolved
double_resumes program sites =
  mut open = Vec::new ()
  | sites.is_empty () =
    return open
  mut each = program.items.iter ()
  loop
    Some item = each.next () else break
    Item::Fn f = item else continue
    mut clauses = f.clauses.iter ()
    loop
      Some clause = clauses.next () else break
      ClauseBody::Plain block = &clause.body else continue
      _ = spent_block block (Vec::new ()) sites $ &mut open
  open

merge : &mut Vec (String, Span) -> Vec (String, Span) -> ()
merge into more =
  mut each = more.into_iter ()
  loop
    Some one = each.next () else break
    | !into.iter ().any (\s -> s.0 == one.0) = into.push one
  ()

spent_block : &Block -> Vec (String, Span) -> &[Span] -> &mut Vec Unresolved -> Vec (String, Span)
spent_block block before sites open =
  mut spent = before
  mut each = block.stmts.iter ()
  loop
    Some stmt = each.next () else break
    spent := spent_expr (&stmt.expr) spent sites open
  spent

spent_expr : &Expr -> Vec (String, Span) -> &[Span] -> &mut Vec Unresolved -> Vec (String, Span)
spent_expr e before sites open =
  | e is Expr::Binding bound                               =
    mut spent = spent_expr (&bound.value) before sites open
    names     = bound.pattern.binders ()
    spent.retain (\s -> !names.contains (&s.0))
    return spent
  | e is Expr::Assign { target, value, .. }                =
    mut spent = spent_expr value before sites open
    | target.as_ref () is Expr::Ident id = spent.retain (\s -> s.0 != id.text)
    return spent
  | e is Expr::Block { body, .. }                          =
    return spent_block body before sites open
  | e is Expr::For { body, .. } or Expr::Loop { body, .. } =
    once = spent_block body before sites open
    return spent_block body once sites open
  | e is Expr::If { then_block, r#otherwise, .. }          =
    mut spent = spent_block then_block (before.clone ()) sites open
    | r#otherwise is Some other = merge (&mut spent) $ spent_block other (before.clone ()) sites open
    merge (&mut spent) before
    return spent
  | e is Expr::Ladder { rows, .. }                         =
    mut spent = before.clone ()
    mut each = rows.iter ()
    loop
      Some one = each.next () else break
      merge (&mut spent) $ spent_block (&one.body) (before.clone ()) sites open
    return spent
  | e is Expr::Case { arms, .. }                           =
    mut spent = before.clone ()
    mut each = arms.iter ()
    loop
      Some arm = each.next () else break
      merge (&mut spent) $ spent_expr (&arm.body) (before.clone ()) sites open
    return spent
  | _                                                      = ()
  found    = RefCell::new $ Vec::new ()
  mut copy = e.clone ()
  crate::visit::rewrite_expr (&mut copy) (Pass::Resumed $ &found)
  mut spent = before
  mut each = found.into_inner ().into_iter ()
  loop
    Some site = each.next () else break
    | !sites.contains (&site.1)                              =
      continue
    | spent.iter ().find (\s -> s.0 == site.0) is Some first =
      | !open.iter ().any (\o -> o.span == site.1) = open.push (Unresolved {
        name = site.0.clone (),
        shown = format! \-> "`{site.0}` is resumed a second time, and a suspended frame is resumed exactly once: a second `resume` would need a copy of the frame, which is an implicit clone, so multi-shot handlers stay declined (`docs/DECLINED.md`, *Effect handlers (resumable), multi-shot*)",
        span = site.1,
        code = Code::DoubleResume,
        related = vec! \-> (first.1, "the first `resume` consumed the frame here".to_string ()),
      })
      continue
    spent.push site
  spent
```
