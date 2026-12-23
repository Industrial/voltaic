# A resumable `do` as states

A `do` block over a `resumable` instance is a computation that can stop at each bind
and be continued later, and whose stopped form is plain data that can be stored. It
lowers to an enum with a variant per stopping point and a `step` function that moves
from one variant to the next. This module holds the model of that machine and the
algorithm that cuts a block into states; [`resumable_machine`](resumable_machine.vlt.md)
drives it and builds the declarations. [doc 125, Resumable Do](<../../../docs/125 - 127 - Resumable Do.md>) is the design.

A `Field` is one local a state stores: its name, its type when Lattice solved it, and
whether it is mutable.

```voltaic
@!voltaic::propagate

import voltaic_ast::Span
import voltaic_lattice::{Local, Outcome}

import crate::nested::{Nested, RUNNING, callee_of, inner_of, slotted}
import crate::resumable_machine::{element_of, held_in, mentioned, row, rust_type, unpure, unpure_expr, unsolved_collection}
import crate::suspend::Suspension

pub const DONE : &str = "Done"
pub const STEP : &str = "step"
pub const SHAPE : &str = "__VLT_SHAPE"
```

A `State` is one variant: the fields it stores, the statements `step` runs from it,
and whether it is waiting on a suspension and not on a bind.

`Next` is where a run of statements goes when it ends: the machine finishes, or it
moves to a target state carrying the named fields.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Field
  pub name   String
  pub ty     (Option String)
  pub is_mut bool
  pub span   Span

@derive Debug Clone PartialEq Eq
pub(crate) data State
  pub(crate) fields (Vec Field)
  pub(crate) body   Block
  pub(crate) span   Span
  pub(crate) awaits bool

@derive Debug Clone PartialEq Eq
pub(crate) data Next
  = Finish
  | Goto
    target usize
    fields (Vec String)
    bump   (Option String)

  needs : Vec String
  needs =
    | it is Next::Goto { fields, .. } = fields.clone ()
    | it is Next::Finish              = Vec::new ()
```

`Machine` is the lowering of one function. It owns the states built so far and the
refusals, and reads the checkpoints, suspensions and solved locals it was given. Its
members are the algorithm:

- `solved` finds the type Lattice gave a local, and `bound` adds a statement's binders
  to the fields in scope.
- `live` keeps the fields that the rest of a segment or its successor still mentions,
  so a state stores only what is used after it.
- `open_state`, `reshape`, `fill` and `await_at` create a state and complete it.
- `goto` and `continued` choose the successor, and `transition` builds the expression
  that constructs the next variant.
- `segment` is the recursion. It walks a run of statements; at each checkpoint it
  opens a state for what follows, ends the current run with a transition to it, and
  continues in the new state. `nest` and `enter` handle a row that draws from another
  resumable function, which runs as a state holding the inner machine.

```voltaic
pub(crate) data Machine
  pub(crate) owner       String
  pub(crate) shape       u64
  pub(crate) nested      (Vec Nested)
  pub(crate) checkpoints (Vec Span)
  pub(crate) suspensions (Vec Suspension)
  pub(crate) locals      (Vec Local)
  pub(crate) outcome     Outcome
  pub(crate) states      (RefCell (Vec State))
  pub(crate) open        (RefCell (Vec Unresolved))

  pub(crate) refuse : Code -> String -> Span -> &str -> ()
  refuse code shown span name =
    open.borrow_mut ().push (Unresolved {
      name = name.to_string (),
      shown,
      span,
      code,
      related = Vec::new (),
    })
    ()

  pub(crate) is_checkpoint : &Stmt -> bool
  is_checkpoint stmt =
    | &stmt.expr is Expr::Binding b = checkpoints.contains (&b.span)
    | _                             = false

  pub(crate) holds : &Expr -> bool
  holds e = held_in (checkpoints.as_slice ()) e

  pub(crate) solved : &str -> Span -> Option String
  solved name within =
    mut each = locals.iter ()
    loop
      Some local = each.next () else break
      | local.is_binder () && local.name == name && within.0 <= local.span.0 && local.span.1 <= within.1 =
        ty = outcome.resolved $ &local.ty
        | ty.is_resolved () =
          return Some $ ty.to_string ()
        return None
    None

  pub(crate) bound : Vec Field -> &Stmt -> Vec Field
  bound env stmt =
    mut out = env
    | &stmt.expr is Expr::Binding b =
      mut walk = b.pattern.binders ().into_iter ()
      loop
        Some name = walk.next () else break
        written =
          | &b.pattern is Pattern::Binding _ && &b.ty is Some ty = Some $ rust_type $ &ty.text
          | _                                                    = it.solved (&name) stmt.span
        out.push (Field {
          is_mut = b.is_mut,
          name,
          ty = written,
          span = stmt.span,
        })
    out

  pub(crate) live : &[Field] -> &[Stmt] -> &Next -> Vec Field
  live env rest next =
    named = mentioned rest
    shown = format! \-> "{rest | ?}"
    needs = next.needs ()
    mut out : Vec Field = Vec::new ()
    mut each = env.iter ().rev ()
    loop
      Some field = each.next () else break
      | out.iter ().any (\f -> f.name == field.name) =
        continue
      used = named.contains (&field.name) || needs.contains (&field.name) || shown.contains (&format! \-> "{{{field.name}}}") || shown.contains (&format! \-> "{{{field.name}:")
      | used = out.push (field.clone ())
    out.reverse ()
    out

  pub(crate) open_state : Vec Field -> Span -> Vec Stmt -> usize
  open_state fields span body =
    mut held = states.borrow_mut ()
    held.push (State {
      fields,
      body = Block {
        stmts = body,
        span,
      },
      span,
      awaits = false,
    })
    held.len () - 1

  pub(crate) await_at : usize -> ()
  await_at at =
    mut held = states.borrow_mut ()
    held[at].awaits := true
    ()

  pub(crate) reshape : usize -> Vec Field -> ()
  reshape at fields =
    mut held = states.borrow_mut ()
    held[at].fields := fields
    ()

  pub(crate) fill : usize -> Vec Stmt -> ()
  fill at body =
    mut held = states.borrow_mut ()
    held[at].body.stmts := body
    ()

  pub(crate) goto : usize -> Option String -> Next
  goto at bump =
    fields = (states.borrow ()[at].fields.iter ().map (\f -> f.name.clone ())).collect ()
    Next::Goto {
      target = at,
      fields,
      bump,
    }

  pub(crate) continued : &[Field] -> &[Stmt] -> &Next -> Span -> Next
  continued env rest next span =
    | rest.is_empty () =
      return next.clone ()
    fields = it.live env rest next
    at     = it.open_state fields span (Vec::new ())
    body   = it.segment rest (env.to_vec ()) next
    it.fill at body
    it.goto at None

  pub(crate) transition : &Next -> Span -> Expr
  transition next span =
    Next::Goto {
      target,
      fields,
      bump,
    } = next else return Expr::Unit {
      span,
    }
    inits = (fields.iter ().map (\f -> FieldInit {
      name = Ident {
        text = f.clone (),
        span,
      },
      value = bumped bump f span,
      span,
    })).collect ()
    Expr::Record {
      head = Box::new $ Expr::Path {
        text = format! \-> "{owner}::{(variant $ *target)}",
        span,
      },
      fields = inits,
      base = None,
      span,
    }

  pub(crate) enter : usize -> &[Field] -> &str -> &Expr -> Span -> Expr
  enter at fields slot value span =
    inits = (fields.iter ().map (\f -> FieldInit {
      name = Ident {
        text = f.name.clone (),
        span,
      },
      value = slotted slot (&f.name) value,
      span,
    })).collect ()
    Expr::Record {
      head = Box::new $ Expr::Path {
        text = format! \-> "{owner}::{(variant at)}",
        span,
      },
      fields = inits,
      base = None,
      span,
    }

  pub(crate) nest : &Stmt -> &Expr -> &[Stmt] -> Vec Field -> &Next -> Vec Stmt -> Vec Stmt
  nest stmt call rest start next done =
    mut out = done
    span    = stmt.span
    Expr::Binding b = &stmt.expr else return out
    Pattern::Binding binder = &b.pattern else
      it.refuse Code::ResumableShape ("a row drawing from another resumable function binds one name, the value that function's `do` finishes with, and this row binds a pattern".to_string ()) span ""
      return out
    called = (callee_of call).unwrap_or_default ()
    Some inner = nested.iter ().find (\k -> k.name == called) else return out
    | inner.owner == *owner =
      it.refuse Code::ResumableShape (format! \-> "`{called}` is the function whose `do` this is, and a state that held its own enum would have no size: a resumable `do` draws from another resumable function, never from itself") span (&called)
      return out
    env    = it.bound start stmt
    fields = it.live (env.as_slice ()) rest next
    target = it.open_state (fields.clone ()) span (Vec::new ())
    body   = it.segment rest (env.clone ()) next
    it.fill target body
    head = it.open_state (Vec::new ()) span (Vec::new ())
    slot = format! \-> "__vlt_inner_{head}"
    mut carried : Vec Field = (fields.iter ().filter (\f -> f.name != binder.text)).cloned ().collect ()
    carried.push (Field {
      is_mut = false,
      name = slot.clone (),
      ty = Some $ inner.owner.clone (),
      span,
    })
    it.reshape head (carried.clone ())
    stepped = Expr::Dot {
      recv = Box::new $ name_at RUNNING span,
      name = Ident {
        text = STEP.to_string (),
        span,
      },
      args = Vec::new (),
      span,
    }
    mut arms : Vec CaseArm = Vec::new ()
    arms.push (CaseArm {
      pattern = Pattern::Apply {
        path = format! \-> "{inner.owner}::{DONE}",
        args = vec! \-> b.pattern.clone (),
        span,
      },
      ty = None,
      r#guard = None,
      body = it.transition (&it.goto target None) span,
      span,
      leading = Vec::new (),
      trailing = None,
    })
    arms.push (CaseArm {
      pattern = Pattern::Binding (Ident {
        text = RUNNING.to_string (),
        span,
      }),
      ty = None,
      r#guard = None,
      body = it.enter head (carried.as_slice ()) (&slot) (&stepped) span,
      span,
      leading = Vec::new (),
      trailing = None,
    })
    it.fill head (vec! \-> row (Expr::Case {
      scrutinee = Box::new $ name_at (&slot) span,
      arms,
      span,
    }) stmt)
    out.push (row (it.enter head (carried.as_slice ()) (&slot) call span) stmt)
    out

  pub(crate) segment : &[Stmt] -> Vec Field -> &Next -> Vec Stmt
  segment stmts start next =
    mut out : Vec Stmt = Vec::new ()
    mut env            = start
    mut at             = 0
    loop
      | at >= stmts.len () =
        break
      stmt = &stmts[at]
      rest = &stmts[at + 1..stmts.len ()]
      | it.is_checkpoint stmt && inner_of stmt is Some call                    =
        return it.nest stmt (&call) rest env next out
      | crate::suspend::paused (suspensions.as_slice ()) stmt is Some pause =
        out.push (crate::suspend::request_row stmt)
        after      = it.bound (env.clone ()) stmt
        mut fields = it.live (env.as_slice ()) rest next
        fields.push (Field {
          name = crate::suspend::REQUEST.to_string (),
          ty = pause.request.as_ref ().map (\t -> rust_type t),
          is_mut = false,
          span = stmt.span,
        })
        target = it.open_state fields stmt.span (Vec::new ())
        it.await_at target
        mut body = vec! \-> crate::suspend::answer_row stmt
        body.extend (it.segment rest after next)
        it.fill target body
        out.push (row (it.transition (&it.goto target None) stmt.span) stmt)
        return out

      | it.is_checkpoint stmt =
        out.push (unpure stmt)
        env := it.bound env stmt
        fields = it.live (env.as_slice ()) rest next
        target = it.open_state fields stmt.span (Vec::new ())
        body   = it.segment rest (env.clone ()) next
        it.fill target body
        out.push (row (it.transition (&it.goto target None) stmt.span) stmt)
        return out

      | &stmt.expr is Expr::Ladder { rows, span } && rows.iter ().any (\r -> r.body.stmts.iter ().any (\s -> it.holds (&s.expr))) =
        join = it.continued (env.as_slice ()) rest next (*span)
        | join == Next::Finish && !rows.iter ().any (\r -> r.condition.is_none ()) =
          it.refuse Code::ResumableShape ("a ladder ending a resumable `do` binds in a row, so every row must give the block's value, and this one has no `| _ =` row".to_string ()) (*span) ""
          return out
        mut arms : Vec Guard = Vec::new ()
        mut each = rows.iter ()
        loop
          Some r = each.next () else break
          arms.push (Guard {
            condition = r.condition.clone (),
            body = Block {
              stmts = it.segment (r.body.stmts.as_slice ()) (env.clone ()) (&join),
              span = r.body.span,
            },
            span = r.span,
          })
        | !rows.iter ().any (\r -> r.condition.is_none ()) = arms.push (Guard {
          condition = None,
          body = Block {
            stmts = vec! \-> row (it.transition (&join) (*span)) stmt,
            span = *span,
          },
          span = *span,
        })
        out.push (row (Expr::Ladder {
          rows = arms,
          span = *span,
        }) stmt)
        return out

      | &stmt.expr is Expr::If { condition, then_block, r#otherwise, span } && it.holds (&stmt.expr) =
        join = it.continued (env.as_slice ()) rest next (*span)
        | join == Next::Finish && r#otherwise.is_none () =
          it.refuse Code::ResumableShape ("an `if` ending a resumable `do` binds in a branch, so both branches must give the block's value, and this one has no `else`".to_string ()) (*span) ""
          return out
        then_rows = it.segment (then_block.stmts.as_slice ()) (env.clone ()) (&join)
        else_rows =
          | r#otherwise is Some other = it.segment (other.stmts.as_slice ()) (env.clone ()) (&join)
          | _                         = vec! \-> row (it.transition (&join) (*span)) stmt
        out.push (row (Expr::If {
          condition = condition.clone (),
          then_block = Block {
            stmts = then_rows,
            span = then_block.span,
          },
          r#otherwise = Some (Block {
            stmts = else_rows,
            span = *span,
          }),
          span = *span,
        }) stmt)
        return out

      | &stmt.expr is Expr::For { binder, source, body, label, span, .. } && body.stmts.iter ().any (\s -> it.holds (&s.expr)) =
        | label.is_some () =
          it.refuse Code::ResumableShape ("a `for` whose body binds is lowered to a state holding its collection and an index, and a labelled `for` is not admitted".to_string ()) (*span) ""
          return out
        Expr::Ident collection = source.as_ref () else
          it.refuse Code::ResumableShape ("a `for` whose body binds keeps its collection in the state, so it loops over a name: bind the collection first, `xs = …`, and draw from `xs.into_iter ()`".to_string ()) (source.span ()) ""
          return out
        Some held = env.iter ().rev ().find (\f -> f.name == collection.text) else
          it.refuse Code::ResumableShape (format! \-> "`{collection.text}` is not bound in this `do` or its function, so the state cannot hold it") collection.span (&collection.text)
          return out
        element = (held.ty.as_deref ().and_then element_of).unwrap_or_default ()
        | element.is_empty ()                       =
          it.refuse Code::ResumableUnsolved (unsolved_collection $ &collection.text) collection.span (&collection.text)
          return out
        | rest.is_empty () && *next == Next::Finish =
          it.refuse Code::ResumableShape ("a resumable `do` ends with a value, and this one ends with a `for`".to_string ()) (*span) ""
          return out
        after = it.continued (env.as_slice ()) rest next (*span)
        without : Vec Field = (env.iter ().filter (\f -> f.name != collection.text)).cloned ().collect ()
        mut needed = body.stmts.clone ()
        needed.extend (rest.iter ().cloned ())
        mut fields = it.live (without.as_slice ()) (needed.as_slice ()) (&after)
        head       = it.open_state (Vec::new ()) (*span) (Vec::new ())
        items      = format! \-> "__vlt_items_{head}"
        index      = format! \-> "__vlt_index_{head}"
        fields.push (Field {
          is_mut = false,
          name = items.clone (),
          ty = held.ty.clone (),
          span = *span,
        })
        fields.push (Field {
          is_mut = false,
          name = index.clone (),
          ty = Some $ "usize".to_string (),
          span = *span,
        })
        it.reshape head (fields.clone ())
        mut inside = fields.clone ()
        inside.push (Field {
          is_mut = false,
          name = binder.text.clone (),
          ty = Some $ element.clone (),
          span = binder.span,
        })
        again = it.goto head (Some $ index.clone ())
        mut looped = vec! \-> row (Expr::Binding $ Box::new (Binding {
          pattern = Pattern::Binding $ binder.clone (),
          ty = None,
          value = Expr::Index {
            recv = Box::new $ name_at (&items) $ *span,
            index = Box::new $ name_at (&index) $ *span,
            span = *span,
          },
          is_mut = false,
          r#otherwise = None,
          span = binder.span,
        })) stmt
        looped.extend (it.segment (body.stmts.as_slice ()) inside (&again))
        bounded = Expr::Binary {
          op = BinaryOp::Lt,
          lhs = Box::new $ name_at (&index) $ *span,
          rhs = Box::new $ Expr::Dot {
            recv = Box::new $ name_at (&items) $ *span,
            name = Ident {
              text = "len".to_string (),
              span = *span,
            },
            args = Vec::new (),
            span = *span,
          },
          span = *span,
        }
        it.fill head (vec! \-> row (Expr::If {
          condition = Condition::plain bounded,
          then_block = Block {
            stmts = looped,
            span = body.span,
          },
          r#otherwise = Some (Block {
            stmts = vec! \-> row (it.transition (&after) (*span)) stmt,
            span = *span,
          }),
          span = *span,
        }) stmt)
        mut entry = Vec::new ()
        mut each = fields.iter ()
        loop
          Some f = each.next () else break
          value =
            | f.name == items = Some $ Expr::Ident $ collection.clone ()
            | f.name == index = Some $ Expr::Num {
              text = "0".to_string (),
              span = *span,
            }
            | _               = None
          entry.push (FieldInit {
            name = Ident {
              text = f.name.clone (),
              span = *span,
            },
            value,
            span = *span,
          })
        out.push (row (Expr::Record {
          head = Box::new $ Expr::Path {
            text = format! \-> "{owner}::{(variant head)}",
            span = *span,
          },
          fields = entry,
          base = None,
          span = *span,
        }) stmt)
        return out

      | &stmt.expr is Expr::Loop { span, .. } && it.holds (&stmt.expr) =
        it.refuse Code::ResumableLoop ("a bind inside a `loop` is not admitted in a resumable `do`: its states would not be a finite list. Draw from a collection instead, `Some x = c.next () else break` over `c = xs.into_iter ()`, which is a `for` whose index the state holds".to_string ()) (*span) ""
        return out

      | it.holds (&stmt.expr) || stray (&stmt.expr) =
        it.refuse Code::ResumableShape ("a bind in a resumable `do` sits in the block itself, an `if` branch or a `for` body: here it is nested in an expression, whose state has no variant to resume at".to_string ()) stmt.span ""
        out.push (stmt.clone ())
        env := it.bound env stmt
      | _                                             =
        out.push (stmt.clone ())
        env := it.bound env stmt
      at += 1
    | *next == Next::Finish =
      Some last = out.pop () else return out
      value = unpure_expr $ &last.expr
      out.push (row (Expr::Call {
        callee = Box::new $ Expr::Path {
          text = format! \-> "{owner}::{DONE}",
          span = last.span,
        },
        args = vec! \-> value,
        is_dollar = false,
        span = last.span,
      }) $ &last)
      return out
    span =
      | out.last () is Some last = last.span
      | _                        = (0, 0)
    out.push (Stmt {
      expr = it.transition next span,
      span,
      leading = Vec::new (),
      trailing = None,
    })
    out
```

Small builders: a loop counter's increment, a variant's name by its index, and a name
at a span.

```voltaic
bumped : &Option String -> &str -> Span -> Option Expr
bumped bump name span =
  | bump.as_deref () == Some name = Some $ incremented name span
  | _                             = None

stray : &Expr -> bool
stray e =
  shown = format! \-> "{e | ?}"
  shown.contains "Draw " || shown.contains "Await "

pub(crate) variant : usize -> String
variant at = format! \-> "__vlt_at{at}"

incremented : &str -> Span -> Expr
incremented name span = Expr::Binary {
  op = BinaryOp::Add,
  lhs = Box::new $ name_at name span,
  rhs = Box::new $ Expr::Num {
    text = "1".to_string (),
    span,
  },
  span,
}

pub(crate) name_at : &str -> Span -> Expr
name_at name span = Expr::Ident (Ident {
  text = name.to_string (),
  span,
})
```
