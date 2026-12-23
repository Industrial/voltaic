# The `step` function of a state machine

`step_of` builds the function that advances a resumable state machine by one state. It
is a `case` over `self` with one arm per state that is not waiting on a suspension:
the arm binds the state's fields and runs the state's body, which ends by constructing
the next state. A finished machine steps to itself, and when any state is a
suspension, one more arm keeps such a state as it is, since only `resume` moves it.
[doc 127, Source Debugging](<../../../docs/127 - 129 - Source Debugging.md>) describes how a debugger steps through the result, and [doc 125, Resumable Do](<../../../docs/125 - 127 - Resumable Do.md>) the
machine.

```voltaic
@!voltaic::propagate

import voltaic_ast::{Span, Trivia, TriviaKind}

import crate::resumable::{DONE, Machine, STEP, State, variant}
import crate::resumable_machine::rebound

pub(crate) step_of : &Machine -> &[State] -> Span -> FnDecl
step_of machine states at =
  owner = machine.owner.clone ()
  mut arms : Vec CaseArm = Vec::new ()
  mut it = states.iter ().enumerate ()
  loop
    Some pair = it.next () else break
    | pair.1.awaits =
      continue
    fields = (pair.1.fields.iter ().map (\f -> RecordPatternField {
      name = Ident {
        text = f.name.clone (),
        span = at,
      },
      pattern = None,
    })).collect ()
    arms.push (CaseArm {
      pattern = Pattern::Record {
        path = format! \-> "{owner}::{(variant pair.0)}",
        fields,
        rest = false,
        span = at,
      },
      ty = None,
      r#guard = None,
      body = Expr::Block {
        label = None,
        body = rebound pair.1,
        span = pair.1.span,
      },
      span = at,
      leading = Vec::new (),
      trailing = None,
    })
  done = Ident {
    text = "__vlt_value".to_string (),
    span = at,
  }
  arms.push (CaseArm {
    pattern = Pattern::Apply {
      path = format! \-> "{owner}::{DONE}",
      args = vec! \-> Pattern::Binding $ done.clone (),
      span = at,
    },
    ty = None,
    r#guard = None,
    body = Expr::Call {
      callee = Box::new $ Expr::Path {
        text = format! \-> "{owner}::{DONE}",
        span = at,
      },
      args = vec! \-> Expr::Ident done,
      is_dollar = false,
      span = at,
    },
    span = at,
    leading = Vec::new (),
    trailing = None,
  })
  | states.iter ().any (\s -> s.awaits) = arms.push (crate::suspend::keep at)
  receiver = Ident {
    text = "self".to_string (),
    span = at,
  }
  FnDecl {
    name = Ident {
      text = STEP.to_string (),
      span = at,
    },
    owner = None,
    sig = Signature {
      params = vec! \-> Param {
        name = Ident {
          text = "__vlt_a0".to_string (),
          span = at,
        },
        ty = Some (TypeExpr {
          text = "self".to_string (),
          span = at,
        }),
        span = at,
      },
      ret = Some (TypeExpr {
        text = "Self".to_string (),
        span = at,
      }),
      generics = Vec::new (),
      bounds = Vec::new (),
      r#given = None,
      predicates = None,
      ensures = None,
      is_const = false,
      is_async = false,
      is_unsafe = false,
      abi = None,
      span = at,
    },
    clauses = vec! \-> Clause {
      patterns = vec! \-> Pattern::Receiver {
        binder = receiver.clone (),
        ty = TypeExpr {
          text = owner.clone (),
          span = at,
        },
        span = at,
      },
      body = ClauseBody::Plain (Block {
        stmts = vec! \-> Stmt {
          expr = Expr::Case {
            scrutinee = Box::new $ Expr::Ident receiver,
            arms,
            span = at,
          },
          span = at,
          leading = Vec::new (),
          trailing = None,
        },
        span = at,
      }),
      wheres = Vec::new (),
      span = at,
      trailing = None,
      leading = Vec::new (),
      refinements = Vec::new (),
    },
    visibility = Visibility::Public,
    span = at,
    leading = vec! \-> Trivia {
      kind = TriviaKind::Attribute,
      text = "allow(unused_mut)".to_string (),
      span = at,
    },
    trailing = None,
    member = true,
    class_block = None,
  }
```
