# The query interface

The editor features ask Lattice questions about one point in a document: what type the
name under the cursor has, what is in scope there, where a name is defined and where it
is used. A `Query` answers them from one walk and one solve of the document, kept
together. The interface is
[doc 109 §2](<../../../docs/109 - 111 - The Query Layer.md#2-the-interface>), and the
table of locals it reads is [§3](<../../../docs/109 - 111 - The Query Layer.md#3-one-table-generalised>).

```voltaic
import voltaic_ast::{Program, Span}

import crate::driver::Outcome
import crate::generate::{Inferred, Report}
import crate::mode::Mode
import crate::row::Row
import crate::scheme::Scheme
import crate::ty::Ty
```

`Site` says what kind of occurrence a local is: a `let`, a parameter, a name bound by a
pattern, a top-level definition, or a reference to one of those.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data Site
  = Let
  | Parameter
  | Matched
  | Defined
  | Reference
```

A `Local` is one occurrence of a name: its span, its type before solving, its site,
whether its type was written, and the span it is visible in. `covers` asks whether an
offset is inside the occurrence. `reaches` asks whether a binder is in scope at an
offset: inside its visible span, and after the binding unless it is a definition, which
is visible throughout.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Local
  pub name    String
  pub span    Span
  pub ty      Ty
  pub site    Site
  pub written bool
  pub visible Span

  pub is_binder : bool
  is_binder = site != Site::Reference

  pub covers : usize -> bool
  covers offset = span.0 <= offset && offset < span.1

  pub reaches : usize -> bool
  reaches offset = it.is_binder () && visible.0 <= offset && offset < visible.1 && (site == Site::Defined || span.1 <= offset)
```

A `Typing` is the answer to "what is this": the name, its span, its solved type, and for
a definition its effect row and for a parameter its mode.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Typing
  pub name String
  pub span Span
  pub ty   Ty
  pub row  (Option Row)
  pub mode (Option Mode)
```

A `Named` is one name in scope, with its type scheme.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Named
  pub name   String
  pub scheme Scheme
  pub span   Span
  pub site   Site
```

`Query` holds the walk's `Report` and the solve's `Outcome`.

- `type_at` takes the innermost local at an offset, follows a reference to its binder,
  and answers its solved type, using a definition's judged signature where there is one.
- `type_of` answers the solved type of the expression with exactly that span.
- `scope_at` lists every binder that reaches the offset and is not shadowed there, a
  free definition with its generalised scheme and anything else monomorphic, sorted by
  name.
- `definition_of` answers the span of a free top-level definition by name.
- `binder_at` answers the binder of the name at an offset, and `uses_of` every span that
  is that binder or a reference resolving to it.
- `lets` lists the `let` bindings with no written type and their solved types, which is
  what inferred-type hints show.

The private helpers resolve a name to its innermost binder in scope, look up the
definition a local belongs to, and read a parameter's mode from its definition's shown
modes.

```voltaic
@derive Debug Clone
pub data Query
  pub report  Report
  pub outcome Outcome

  pub type_at : usize -> Option Typing
  type_at offset =
    local = (it.local_at offset)?
    binder =
      | local.site == Site::Reference = it.binder_of (&local.name) local.span.0
      | _                             = Some local
    defined = binder.and_then (\b -> it.defined_by b)
    ty =
      | local.site == Site::Defined && defined is Some d = d.judged (&outcome)
      | _                                                = outcome.resolved $ &local.ty
    Some (Typing {
      name = local.name.clone (),
      span = local.span,
      ty,
      row = defined.map (\d -> d.row.clone ()),
      mode = binder.and_then (\b -> it.mode_of b),
    })

  pub type_of : Span -> Option Ty
  type_of span = (report.store.expressions ().iter ().rev ().find (\e -> e.0 == span)).map (\e -> outcome.resolved (&e.1))

  pub scope_at : usize -> Vec Named
  scope_at offset =
    mut found : Vec Named = Vec::new ()
    mut it1 = report.store.locals ().iter ()
    loop
      Some local = it1.next () else break
      | !local.reaches offset || it.binder_of (&local.name) offset != Some local =
        continue

      | local.site == Site::Defined && it.defined_by local is Some d =
        | d.owner.is_none () = found.push (Named {
          name = local.name.clone (),
          scheme = crate::scheme::generalise (&d.judged (&outcome)) (&[]),
          span = local.span,
          site = local.site,
        })
        continue
      found.push (Named {
        name = local.name.clone (),
        scheme = Scheme::monomorphic $ outcome.resolved (&local.ty),
        span = local.span,
        site = local.site,
      })
    found.sort_by (\a b -> a.name.cmp (&b.name))
    found

  pub definition_of : &str -> Option Span
  definition_of name =
    mut it1 = report.store.locals ().iter ()
    loop
      Some local = it1.next () else break
      | local.site == Site::Defined && local.name == name && (it.defined_by local).is_some_and (\d -> d.owner.is_none ()) =
        return Some local.span
    None

  pub binder_at : usize -> Option Local
  binder_at offset =
    local = (it.local_at offset)?
    | local.site == Site::Reference = (it.binder_of (&local.name) local.span.0).cloned ()
    | _                             = Some $ local.clone ()

  pub uses_of : &Local -> Vec Span
  uses_of binder =
    mut found : Vec Span = Vec::new ()
    mut each = report.store.locals ().iter ()
    loop
      Some local = each.next () else break
      | local.name != binder.name || found.contains (&local.span) =
        continue

      | local == binder || local.site == Site::Reference && it.binder_of (&local.name) local.span.0 == Some binder = found.push local.span
    found.sort ()
    found

  pub lets : Vec (Span, Ty)
  lets = ((report.store.locals ().iter ().filter (\l -> l.site == Site::Let && !l.written)).map (\l -> (l.span, outcome.resolved (&l.ty)))).collect ()

  local_at : usize -> Option (&Local)
  local_at offset = (report.store.locals ().iter ().filter (\l -> l.covers offset)).min_by_key (\l -> l.span.1 - l.span.0)

  binder_of : &str -> usize -> Option (&Local)
  binder_of name offset = (report.store.locals ().iter ().filter (\l -> l.name == name && l.reaches offset)).min_by_key (\l -> (l.visible.1 - l.visible.0, usize::MAX - l.span.0))

  defined_by : &Local -> Option (&Inferred)
  defined_by local =
    | local.site != Site::Defined =
      return None
    report.definitions.iter ().find (\d -> d.name == local.name && d.span.0 <= local.span.0 && local.span.1 <= d.span.1)

  mode_of : &Local -> Option Mode
  mode_of local =
    | local.site != Site::Parameter =
      return None
    binder = crate::infer_mode::binder_of $ &local.name
    owner  = ((report.definitions.iter ().filter (\d -> d.span.0 <= local.span.0 && local.span.1 <= d.span.1)).min_by_key (\d -> d.span.1 - d.span.0))?
    (owner.shown_modes ().iter ().find (\m -> m.0 == binder)).map (\m -> m.1)
```

`Query::of` walks a program and solves it; `Query::importing` does the same with the
declarations of the program's dependencies in view.

```voltaic
pub Query::of : &Program -> Self
Query::of program =
  report  = crate::generate::walk program
  outcome = crate::driver::solve_with (&report.store) (&report.known)
  Query {
    report,
    outcome,
  }

pub Query::importing : &Program -> &crate::declarations::Declarations -> Self
Query::importing program imported =
  report  = crate::generate::walk_with program imported
  outcome = crate::driver::solve_with (&report.store) (&report.known)
  Query {
    report,
    outcome,
  }
```
