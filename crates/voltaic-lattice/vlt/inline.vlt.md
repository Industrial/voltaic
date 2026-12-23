# Inline modules

A `module name` with a body written in place is solved as a program of its own, and its
definitions are seen from outside under the module's name. How this fits the rest of
the walk is
[doc 92 §13](<../../../docs/92 - 94 - The Lattice Crate.md#13-inline-modules-industrialvoltaic603-2026-12-21>).

```voltaic
import voltaic_ast::{Item, Program}

import crate::generate::Inferred
import crate::ty::Ty
import crate::variable::Variable
```

`inline_modules` walks each inline module's items as a `Program` that keeps the outer
program's labels and units, with the declarations the caller imported, and solves the
constraints of that walk. Each definition comes back named `module::name`. A definition
whose solved type still holds a hole, or whose error union is generated, is given an
opaque hole instead, so a caller outside the module does not settle it. The module's
globals come back under the prefixed name too.

```voltaic
pub(crate) inline_modules : &Program -> &crate::declarations::Declarations -> (Vec Inferred, Vec (String, Ty))
inline_modules program imported =
  mut definitions = Vec::new ()
  mut globals     = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Module m && m.items.as_ref () is Some items =
      inside = Program {
        items = items.clone (),
        span = m.span,
        trailing = Vec::new (),
        labels = program.labels.clone (),
        units = program.units.clone (),
      }
      report  = crate::generate::walk_with (&inside) imported
      outcome = crate::driver::solve_with (&report.store) (&report.known)
      mut it1 = report.definitions.iter ()
      loop
        Some definition = it1.next () else break
        resolved = outcome.resolved $ &definition.ty
        open     = !resolved.holes ().is_empty () || report.unions.iter ().any (\u -> u.is_generated () && u.function == definition.name)
        ty =
          | open = Ty::hole $ Variable::new $ u32::MAX - 2
          | _    = resolved
        definitions.push (Inferred {
          name = format! \-> "{m.name.text}::{definition.name}",
          ty,
          ...definition.clone ()
        })
      mut it1 = report.globals.iter ()
      loop
        Some global = it1.next () else break
        globals.push (format! \-> "{m.name.text}::{global.0}", global.1.clone ())
  (definitions, globals)
```
