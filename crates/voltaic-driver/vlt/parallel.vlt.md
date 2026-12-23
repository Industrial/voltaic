# What a `par` body may do

`par` runs its body on several threads, so the body's effect row may hold only `panic`.
This check reads the row of every `par` body from Lattice and refuses one that holds
anything else, naming the effect. [doc 108, Safe Data Parallelism](<../../../docs/108 - 110 - Safe Data Parallelism.md>) is the design.

`Plan` carries the rows of the program's definitions and of the current function's
parameters. With `probing` set the walk only notes that a `par` exists.

```voltaic
import std::cell::RefCell

import voltaic_ast::{ClassMember, Expr, FnDecl, Item, Program, Span}
import voltaic_diag::Code
import voltaic_lattice::{Effect, Outcome, Report, Row}

import crate::annotate::Unresolved
import crate::visit::Pass

const ADMITTED_HELP : &str = "`par` runs its body on several threads at once, so the body's row may hold only `panic`, which is re-raised in the caller with the worker's own payload. A body that performs `io`, writes through `mut`, suspends with `async`, fails with `fail` or `none`, or may `diverge` (a `loop`, or recursion that is not structural) is refused. Move the effect out of the comprehension, or write the sequential `[…]` (#154)."
const PARAMETER_HELP : &str = "`par` runs its body on several threads at once, so the body's row may hold only `panic`. A function passed in as a parameter carries its caller's row, which is not known where the `par` is written, so a body that calls one is refused. Call a named function instead, or write the sequential `[…]` (#154)."

@derive Debug PartialEq Eq
pub data Plan
  pub known      (Vec (String, Row))
  pub parameters (RefCell (Vec (String, Row)))
  pub probing    bool
  pub refused    (RefCell (Vec Unresolved))
```

`check` first probes, and returns at once for a program with no `par`, which is nearly
all of them. Only then does it ask Lattice for the rows in scope and walk each function
with its parameters' rows.

```voltaic
pub(crate) check : &mut Program -> &Report -> &Outcome -> Vec Unresolved
check program report outcome =
  probe = Plan {
    known = Vec::new (),
    parameters = RefCell::new $ Vec::new (),
    probing = true,
    refused = RefCell::new $ Vec::new (),
  }
  crate::visit::rewrite_program program (Pass::Parallel $ &probe)
  | probe.refused.borrow ().is_empty () =
    return Vec::new ()
  scope = voltaic_lattice::row_scope (report.definitions.as_slice ()) (report.unions.as_slice ()) program outcome
  plan = Plan {
    known = scope.0,
    parameters = RefCell::new $ Vec::new (),
    probing = false,
    refused = RefCell::new $ Vec::new (),
  }
  mut it = program.items.iter_mut ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f           = check_fn f (&plan) $ scope.1.as_slice ()
    | item is Item::Instance block =
      mut it1 = block.members.iter_mut ()
      loop
        Some member = it1.next () else break
        | member is ClassMember::Method f = check_fn f (&plan) $ scope.1.as_slice ()
    | _                            =
      _ = plan.parameters.replace $ Vec::new ()
      crate::visit::rewrite_item item (Pass::Parallel $ &plan)
  mut open = plan.refused.into_inner ()
  open.sort_by_key (\u -> u.span)
  open
```

`check_site` is the hook: at a `par` it computes the body's row and refuses each effect
in it that is not admitted. An effect that comes from calling a function parameter
gets its own help, since the caller decides what that parameter does.

```voltaic
check_fn : &mut FnDecl -> &Plan -> &[(String, Vec (String, Row))] -> ()
check_fn f plan parameters =
  _ = plan.parameters.replace $ voltaic_lattice::parameters_of parameters (&f.name.text)
  crate::visit::rewrite_fn f (Pass::Parallel plan)
  ()

pub(crate) check_site : &mut Expr -> &Plan -> ()
check_site e plan =
  Expr::Comprehension {
    element,
    qualifiers,
    parallel,
    span,
    ..
  } = e else return ()
  | !*parallel =
    return ()

  | plan.probing =
    plan.refused.borrow_mut ().push (refusal (*span) (String::new ()) ADMITTED_HELP)
    return ()
  mut known = plan.parameters.borrow ().clone ()
  known.extend (plan.known.iter ().cloned ())
  body    = voltaic_lattice::parallel_body_row element (qualifiers.as_slice ()) (known.as_slice ())
  refused = body.without (&Effect::Panics)
  | refused.is_empty () =
    return ()
  effects : Vec String = (refused.effects ().iter ().map (\found -> format! \-> "`{found}`")).collect ()
  | effects.is_empty () =
    plan.refused.borrow_mut ().push (refusal (*span) ("the body of this `par` calls a function parameter, whose row is its caller's and not known here".to_string ()) PARAMETER_HELP)
    return ()
  listed = effects.join ", "
  plan.refused.borrow_mut ().push (refusal (*span) (format! \-> "the body of this `par` has {listed} in its row, and a `par` body may only `panic`") ADMITTED_HELP)
  ()

refusal : Span -> String -> &str -> Unresolved
refusal span shown help = Unresolved {
  name = help.to_string (),
  shown,
  span,
  code = Code::ParallelShape,
  related = Vec::new (),
}
```
