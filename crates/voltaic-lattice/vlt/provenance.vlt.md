# Provenance

Every constraint in the store carries a `Provenance`: the span of source that produced it,
the reason it was generated, and, when it was derived from another constraint, that
constraint's index. Following `derived_from` back to a root is how an explanation names the
code a conclusion came from
([doc 92 §1.3](<../../../docs/92 - 94 - The Lattice Crate.md#13-provenance-is-a-correctness-requirement-not-a-debug-feature>)).

```voltaic
import voltaic_ast::Span
```

A `Provenance` is a span, a `Reason` and an optional parent index. `is_root` is true when it
has no parent.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data Provenance
  pub span         Span
  pub reason       Reason
  pub derived_from (Option usize)

  pub is_root : bool
  is_root = derived_from.is_none ()
```

`at` makes a root provenance, and `from` one derived from the constraint at `parent`. The
tests check both forms.

```voltaic
pub Provenance::at : Span -> Reason -> Self
Provenance::at span reason = Provenance {
  span,
  reason,
  derived_from = None,
}

pub Provenance::from : usize -> Span -> Reason -> Self
Provenance::from parent span reason = Provenance {
  span,
  reason,
  derived_from = Some parent,
}

test "a root provenance has no parent"
  p = Provenance::at (0, 4) Reason::LiteralKind
  assert! \-> p.is_root ()
  assert_eq! \-> p.span \-> (0, 4)

test "a derived provenance names the constraint it came from"
  p = Provenance::from 7 (10, 14) Reason::FieldAccess
  assert! \-> !p.is_root ()
  assert_eq! \-> p.derived_from \-> Some 7
```
