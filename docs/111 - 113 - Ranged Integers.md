# 111 — Plan 113: Ranged integers

Industrial/voltaic#156. `data Percent = 0..=100` declares a bounded integer: a newtype over
the smallest integer that holds the range, whose literals are checked where they are written
and whose other values enter through one generated constructor.

The idea is Ada's and Pascal's range types. Bounded quantities — percentages, ports, months —
are common, and their bounds usually live only in a comment.

## 1. Rulings this plan implements

| Date | Ruling | Where it lands |
|---|---|---|
| 2026-12-09 (#321) | The spelling is `data Percent = 0..=100`: a new type is declared with `data`, so no keyword is added | §2 |
| 2026-12-12, triage 1 | The representation is the smallest integer that fits, unsigned when the lower bound is ≥ 0 (`0..=100` → `u8`, `-1..=1` → `i8`); a trailing type overrides it, `data Port = 1..=65535 u16` | §2, §3 |
| 2026-12-12, triage 2 | A literal is checked against the bounds by direct comparison in Lattice, without Z3; a non-literal enters only through `new` | §4 |
| 2026-12-12, triage 3 | The field stays private; `get(self) -> u8` and `From<Percent> for u8` read it | §3 |
| 2026-12-12, triage 4 | No operator impls in v1; a `Percent` parameter supplies its bounds as a hypothesis to the refinement solver | §5 |
| 2026-12-12, triage 5 | The only constructor is `new -> Option<Percent>`; no `TryFrom` | §3 |
| 2026-12-12, triage 6 | No dependency on #52; reuse its checking-constructor path (#52's ruling Q5) | §5 |

## 2. Surface

```voltaic
data Percent = 0..=100
pub data Port = 1..=65535 u16
data Offset = -12..=14
```

After `data Name =`, an integer literal (optionally negative) starts a range rather than a
constructor, so the declaration is recognised by one token of lookahead and nothing that
parsed before changes meaning. The bounds are decimal integers, `_` separators allowed, both
inclusive. A trailing lowercase name picks the representation.

`VLT0156` refuses an empty range (`10..=1`), a bound that is not a decimal integer within
`i128`, a written type that is not one of `u8` … `u128`, `i8` … `i128`, and a written type that
cannot hold the range. `usize` and `isize` are not offered: their limits depend on the target.

`voltaic fmt` writes the declaration back as written, bounds and type included.

## 3. Lowering

```rust
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
#[repr(transparent)]
struct Percent(u8);

impl Percent {
    const fn new(value: u8) -> Option<Percent> {
        match value {
            0..=100 => Some(Percent(value)),
            _ => None,
        }
    }

    const fn get(self) -> u8 {
        self.0
    }
}

impl From<Percent> for u8 {
    fn from(value: Percent) -> u8 {
        value.0
    }
}
```

The parser fills the declaration in as a one-field newtype, so derives, visibility and
`#[repr(transparent)]` come from the existing data path; the emitter adds the two `impl`s.
`new` and `get` take the type's visibility, and a private type's `impl` carries
`#[allow(dead_code)]` so an unused `get` is not a warning in the user's build.

The check is a `match` on the range, written with the declared bounds. Two alternatives were
measured and rejected: the comparison `value >= 1 && value <= 65535` is clippy's
`manual_range_contains`, and a bound equal to the representation's limit (`value >= 0` on a
`u8`) is rustc's `unused_comparisons`. A range that covers its whole representation
(`0..=255` on `u8`) gets `Some(Byte(value))`, because a `match` with an unreachable `_` arm is
rustc's `unreachable_patterns`.

The guard is printed from the bounds by the emitter rather than by `contract.vlt`'s predicate
printer. The emitter depends on neither Lattice nor the solver, and the printer writes the
human form (`it.0 >= 0 and it.0 <= 100`) used by the sidecar and the diagnostics, which is
where #52's Q5 asked for it to be shared (§5).

## 4. Literals

Lattice records every numeric literal's type variable (`Store::literal_hole`). After solving,
`voltaic_lattice::ranged_literals` lists those that resolved to a ranged type declared in the
file, and the driver (`crates/voltaic-driver/vlt/ranged.vlt.md`) compares each with the bounds and
rewrites it to

```rust
const { Percent::new(50).unwrap() }
```

so rustc evaluates the same check again at compile time, and the value is a constant at run
time. A negated literal `-5` is typed as its literal, so it is checked as `-5`. A literal
outside the range is `VLT0805`, at the literal.

A literal reaches this path only where Lattice infers its type: a binding's ascription, an
argument, a return value. A literal inside a macro's arguments (`println!`), and any literal at
a ranged type declared in another file, stays a plain integer, and rustc reports `E0308` against
the `.vlt`; the fix is `Percent::new`. Neither case is a guess.

## 5. Refinements

`checked_types` (`contract.vlt`, #52) yields a `Checked` for every ranged declaration, marked
`ranged`, with the predicate `it.0 >= low and it.0 <= high` and the check `Percent::new`. That
one entry does four things through #52's path:

- a parameter `p : Percent` is a hypothesis `p.0 >= low and p.0 <= high`, and `p` keeps it
  across method calls, as a parameter of an integer type does, because a ranged value cannot
  be changed in place (`hypothesis.vlt`, `ranged_of`);
- on the `Some` branch of `Percent::new x` the same holds of the binder;
- a construction `Percent e` in the declaring file is proved like a refined call;
- the sidecar publishes `Percent refines it.0 >= 0 and it.0 <= 100 by Percent::new`.

The fragment reads `p.get ()` as `p.0`, so `scaled (p.get ())` against `scaled (n where n <= 100)`
is proved (`tests/refine/ranged_percent.vlt.md`). A bound outside `i64` is left out of the
predicate; the solver then knows less, never something false.

The `new` is generated, so the `@voltaic::refine check` hook and the shape check `VLT0804` do not
apply to a ranged declaration.

## 6. Limits

- No arithmetic on the type: `p + q` is rustc's `E0369`. Arithmetic is on `get`, and the result
  re-enters through `new`.
- Literals are checked per file, and only where Lattice reaches them (§4).
- `.get ()` is read as `.0` by the refinement fragment for every receiver, because the fragment
  has no types. On a value with no hypothesis about `.0` that proves nothing new. The one case it
  would misread is a #52 refined type that also defines its own `get` returning something other
  than its field; such a type should name that method differently.
- A pattern literal (`| p is 5`) is not lowered; match on `p.get ()`.

## 7. Evidence

- `examples/ranged.vlt.md` and its golden: `new` returns `None` outside the range.
- `crates/voltaic-cli/tests/ui/ranged_literal_outside.vlt.md` (`VLT0805`), `ranged_empty.vlt` and
  `ranged_narrow.vlt` (`VLT0156`).
- `tests/refine/ranged_percent.vlt.md`: the parameter and `Some`-branch hypotheses.
- `benchmarks/pairs/ranged.vlt.md`: a `Percent` and a literal compile to the same IR as `u8`.
