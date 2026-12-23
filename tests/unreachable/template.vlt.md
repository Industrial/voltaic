# Deriving templates

Deriving templates are deleted, so this program must fail, which it does at its first
`deriving template` with `VLT0118`.

Two capabilities went with the construct, and both are recorded in `docs/DECLINED.md`.
Per-declaration forwarding (`Forward`, `Zeroed`: one impl written once and stamped onto
each type naming it) has no current form; the nearest is an impl per type, or a
class-constraint receiver, `describe (s impl Display) = …`, when one blanket impl serves.
Declaration reflection (`Fields`, `FieldNames`) has no form either.

```voltaic
import std::fmt::{Display, Formatter, Result}

-- The template. `Target` stands for the declaration's own type name and
-- `Field0` for its first field — the whole vocabulary, which is what keeps the
-- substitution textual and this row small.
deriving template Forward
  instance Display Target
    fmt : &Self -> &mut Formatter<'_> -> Result
    fmt it f = Display::fmt (&it.Field0) f

-- A second one, because the table is a table: a `deriving` list may name both,
-- and each emits its own `impl` in the order written.
deriving template Zeroed
  instance Target
    pub zero : Self
    zero = Target $ Default::default ()

newtype Meters = Meters f64
  deriving (Debug, Clone, Copy, PartialEq, Forward, Zeroed)

newtype Label = Label String
  deriving (Debug, Clone, Forward)

-- Leaf 3's **repetition**. `Fields` is every field as a `self` access and
-- `FieldNames` is every field's name as a string literal, so one template
-- visits a declaration whose shape it has never seen — which is §3 case 2, the
-- case a substitution-only implementation passes case 1 and fails.
deriving template Labelled
  instance Labelled Target
    labelled : &Self -> String
    labelled it = zip_pairs (&[FieldNames]) (&[Fields])

data Point {
  pub x u32,
  pub y u32,
}
  deriving (Debug, Clone, Labelled)

data Triple {
  pub a u32,
  pub b u32,
  pub c u32,
}
  deriving (Debug, Clone, Labelled)

-- The class the template implements, and the helper its body calls. Both are
-- ordinary declarations: a template names what already exists, which is the
-- property §1.3 asks for — no implied dependency, nothing fabricated.
class Labelled
  labelled : &Self -> String

-- One `name=value` pair. Lifted out of the chain below rather than written as
-- a lambda there, because rustfmt's `chain_width` would break the chain across
-- lines and `generated_rust_is_rustfmt_clean` compares bytes. The emitter has a
-- `chain_width` constant for the shapes it controls; a chain the author writes
-- is the author's to keep short.
one_pair : (&&str, &u32) -> String
one_pair pair = format! \-> "{pair.0}={pair.1}"

zip_pairs : &[&str] -> &[u32] -> String
zip_pairs names values =
  paired = names.iter ().zip (values.iter ())
  pairs : Vec String = (paired.map one_pair).collect ()
  pairs.join ", "

pub main : ()
main =
  width = Meters 2.5
  name = Label $ "hallway".to_string ()
  -- `Display` from the template and `Debug` from Rust's own derive, out of the
  -- same `deriving` list — which is the property §1.3 asked for: a template is
  -- a name in that list and nothing else.
  println! \-> "{width} m of {name}"
  println! \-> "{width | ?}"
  zero = Meters::zero ()
  println! \-> "zero is {zero} m"
  -- Two declarations of different widths, one template. The two-field case
  -- would pass with a substitution that handled only `Field0`; the three-field
  -- case is what proves the repetition is a loop.
  println! \-> "{(.labelled (&Point { x = 1, y = 2 }))}"
  println! \-> "{(.labelled (&Triple { a = 3, b = 4, c = 5 }))}"
  ()
```
