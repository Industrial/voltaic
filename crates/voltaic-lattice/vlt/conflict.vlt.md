# Mode conflicts

A parameter whose written type pins it shared (`&T`, or a `&self` receiver) while the
body needs it unique is a conflict: the written mode is below what the code demands.
This module finds those, and the driver reports each one as `VLT0601`. The rule is
[doc 94 §10.8](<../../../docs/94 - 96 - Mode Inference.md#108-vlt0601-a-written-pin-below-a-unique-demand-leaf-5-first-half>).

```voltaic
import voltaic_ast::Span

import crate::mode::Mode
```

A `ModeConflict` names the function and the binder, the mode written and the mode
demanded, the span of the pin and the span of the use that demands more.

```voltaic
@derive Debug Clone PartialEq Eq
pub data ModeConflict
  pub name     String
  pub binder   String
  pub written  Mode
  pub demanded Mode
  pub pinned   Span
  pub used     Span
```

`mode_conflicts` visits every function and method of a program, with the type that owns
a method, and collects the conflicts of each.

```voltaic
pub mode_conflicts : &Program -> &[Inferred] -> Vec ModeConflict
mode_conflicts program definitions =
  known     = crate::declarations::collect program
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    owner = crate::raise::owner_in item
    mut it1 = (crate::raise::methods_of item).into_iter ()
    loop
      Some f = it1.next () else break
      found.extend (conflicts_in f (owner.as_deref ()) definitions $ &known)
  found
```

`conflicts_in` looks at each parameter whose written pin is `Shared` and asks
`mutated_at` where, if anywhere, the body needs it unique.

```voltaic
conflicts_in : &FnDecl -> Option (&str) -> &[Inferred] -> &crate::declarations::Declarations -> Vec ModeConflict
conflicts_in f owner definitions known =
  mut found = Vec::new ()
  mut it = f.sig.params.iter ()
  loop
    Some p = it.next () else break
    Some written = written_pin p else continue
    | written != Mode::Shared =
      continue
    binder = crate::infer_mode::binder_of $ &p.name.text
    | mutated_at f owner binder definitions known is Some used = found.push (ModeConflict {
      name = f.name.text.clone (),
      binder = binder.to_string (),
      written,
      demanded = Mode::Unique,
      pinned = pin_span f p,
      used,
    })
  found
```

`written_pin` reads a receiver's mode from its spelling and any other parameter's from
its written type; `pin_span` is that written type's span, or the function's name when
there is none.

```voltaic
written_pin : &Param -> Option Mode
written_pin p =
  | Mode::of_receiver (&p.name.text) is Some receiver =
    return Some receiver
  written = p.ty.as_ref ()?
  Some $ Mode::of_written $ &~crate::annotation::read written

pin_span : &FnDecl -> &Param -> Span
pin_span f p =
  | p.ty.as_ref () is Some written =
    return written.span
  f.name.span
```

`mutated_at` answers the first place a binder is demanded unique: a direct demand from
mode inference, or a method call on it whose receiver mode, looked up for the
receiver's type, is `Unique`.

```voltaic
mutated_at : &FnDecl -> Option (&str) -> &str -> &[Inferred] -> &crate::declarations::Declarations -> Option Span
mutated_at f owner binder definitions known =
  mut it = (crate::infer_mode::demands_of $ f.clauses.as_slice ()).into_iter ()
  loop
    Some demand = it.next () else break
    | demand.name == binder && demand.mode == Mode::Unique =
      return Some demand.span
  mut it = (crate::infer_mode::reached_on $ f.clauses.as_slice ()).into_iter ()
  loop
    Some call = it.next () else break
    | call.1[0] != binder =
      continue
    target = crate::raise::receiver_type f owner (call.1.as_slice ()) known
    | crate::raise::receiver_mode definitions (&call.0) (target.as_deref ()) == Some Mode::Unique =
      return Some call.2
  None
```
