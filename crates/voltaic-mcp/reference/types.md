# Voltaic reference: 1.3 Types

Section `types` of the Voltaic language reference, `docs/GRAMMAR.md` §1.3 Types. `voltaic_reference` with no `section` lists every section. Generated from `docs/GRAMMAR.md` §1, `examples/` and the diagnostic code table by `crates/voltaic-mcp/tests/reference.rs`; do not edit it by hand. Regenerate with `VOLTAIC_UPDATE=1 cargo test -p voltaic-mcp --test reference`.

A grade of `PASSTHROUGH` means the Rust construct is written unchanged; `SUGARED` means it is reached through a different spelling, given in the note.

## Constructs that work

| Construct | Grade | Evidence and note |
|---|---|---|
| Paths and generic arguments | `PASSTHROUGH` | `examples/generic.vlt.md` — a type is verbatim text (doc 03 §14.1) |
| References, `&mut` | `PASSTHROUGH` | `examples/class.vlt.md` |
| The receiver, marked in a type | `SUGARED` | `examples/receiver.vlt.md` — plan 67. The receiver is written as its type, `Self`, `&Self`, `&mut Self` or `mut Self`, in the first position, and the borrow prefix chooses between `self`, `&self`, `&mut self` and `mut self`. It was spelled `&self` at any position until #320 deleted the `self` keyword (`VLT0118`, respelled by `voltaic migrate`); `minus : &Self -> u32 -> u32` and `plus : &Self -> u32 -> u32` emit byte-identical Rust |
| Raw borrows `&raw const`, `&raw mut` | `PASSTHROUGH` | `crates/voltaic-cli/tests/run/raw_borrow.vlt.md` — Industrial/voltaic#284. `raw` is contextual after `&` and costs no keyword: `&raw` followed by `const` or `mut` is the raw borrow, and `&raw` followed by anything else is still `&` applied to the name `raw`. Emitted verbatim (`&raw const n`, `&raw mut n`). Additive: no existing program changes its generated Rust |
| Raw pointers | `PASSTHROUGH` | `examples/reachability.vlt.md` — verbatim, as any type is |
| Tuples | `PASSTHROUGH` | `examples/destructuring.vlt.md` |
| Arrays and slices | `PASSTHROUGH` | `examples/arrays.vlt.md` |
| Trait objects `dyn Trait` | `PASSTHROUGH` | `examples/generic.vlt.md` — 4.0 (#525, doc 141 §6.2): `dyn` is not a keyword; it is read as one only where a type begins (after a spaced `:`, `->`, `&`, `mut`, a lifetime, `(`, `<`, `,`, `[`, `+` or `=>`, or before a capitalised name, `Self`, a lifetime or `for`) and is a name elsewhere (`crates/voltaic-cli/tests/run/keyword_freed.vlt.md`) |
| `impl Trait`, argument and return | `PASSTHROUGH` | `examples/generic.vlt.md` — plan 25. 4.0 (#525, doc 141 §6.1): `impl` is contextual on the same rule as `dyn` in the row above, so `scaled dyn impl` is a call, and the class-constraint receiver `(s impl Display)` still reads it before the capitalised bound |
| Function pointers and `Fn` bounds | `SUGARED` | `examples/function_pointer.vlt.md`, `crates/voltaic-cli/tests/run/arrow_positions.vlt.md`, `crates/voltaic-cli/tests/run/arrow_ascription.vlt.md` — 4.0 (#525, doc 141 §6, finished): a parenthesised arrow is `impl Fn` in a parameter or a result (curried arrows uncurried) and a `fn` pointer in a field, a variant, a type argument, a local ascription, a module-scope value's type, a type alias or inside another arrow; `fn (…)`, `dyn (…)` and `impl FnMut (…)` override. The Rust-style `fn(…)`, `impl Fn(…)` and `dyn Fn(…)` are retired (`VLT0118`), and `migrate4/arrow_type` respells them. `fn` is never taken for a type variable, and is the pointer marker only before `(`. Function pointers first reached Rust with issue #20; regraded from `PASSTHROUGH` at #542, since the arrow is a different spelling |
| Lifetimes | `PASSTHROUGH` | `examples/strings.vlt.md` — `&'static str`; carried verbatim, so there is no separate construct |
| Generic parameters and bounds | `SUGARED` | `examples/generic.vlt.md` — a **bound clause** read off `=>` (doc 18 §2.2), not `where`. **The clause accepts only `Trait var`**, where the trait is a bare type identifier and the variable a bare lowercase word; `Ord t` and `Ord t, Clone t` work and the six rows below do not. This row read as unrestricted until plan 84 leaf 0 measured it. A signature has **one** clause: a second `=>`, as in `Describe a => Describe b => …`, is `VLT0120` naming `(Describe a, Describe b) =>` (#648, `crates/voltaic-cli/tests/ui/bound_clause_chained.vlt.md`) |
| `where` clauses | `SUGARED` | `examples/generic.vlt.md` — the same bound clause, with the same restriction. Voltaic's own `where` introduces **local bindings** and is a different construct, graded on the row below |
| The verbatim binder, `given <…>` | `SUGARED` | `examples/binder.vlt.md`, `crates/voltaic-cli/tests/migrate4/given/signatures.migrated.vlt.md` — 4.0 (#523, doc 141 §4.1): `given` is replaced by the `=>` clause and the signature's `where`; `migrate4/given` hoists its bounds. The four rows below name each shape's 4.0 spelling. The 3.x `given <…>` still builds until #523 retires it, because its rewrite cannot yet respell a closure bound written Rust's way (`F: FnOnce(A) -> B`). It was plan 84 leaf 1. Doc 03 §14.1's argument applied one level up: a **type** is carried verbatim, and so now is the **binder**. `given` turns doc 18 §2.2's synthesis off for its signature entirely — no generic list, no `=>` bounds, no type rewrite (plan 84 §1.6) — so lowercase spine atoms are ordinary verbatim types. The six rows below are what it bought, each `UNREACHABLE` until this row |
| A bound whose trait has type arguments | `SUGARED` | `examples/binder.vlt.md`'s `shout`, `crates/voltaic-cli/tests/run/class_block_constrained.vlt.md` — 4.0 (#523): a clause entry with juxtaposed arguments and the variable last, `Into String t => t -> String`, `IntoIterator (Item = u64) i`. In 3.x, still building until #523: `given <T: Into<String>>`. **The largest of the six**: `T: Into<String>`, `U: From<T>`, `I: IntoIterator<Item = T>` and `F: Fn(i32) -> i32` are all this shape. Through `=>` it is still unreachable — `Into<String> t` is not `Trait var` — and that is now **`VLT0120`** rather than the silent swallowing plan 84 leaf 0 measured, which emitted `x: Into<String> T FatArrow T` and `E0782` |
| A projection predicate | `SUGARED` | `examples/binder.vlt.md`'s `total` — a signature-position `where`, which is doc 03 §14.2's declared role for that position and was unimplemented until plan 84 leaf 3. The `=>` clause pairs a trait with a *variable*, so a path has no position in it |
| A relaxed bound `?Sized` | `SUGARED` | `examples/binder.vlt.md`'s `width` — 4.0 (#523): the clause entry `?Sized t`. In 3.x, still building until #523: `given <T: ?Sized>`. Plan 84 leaf 0 found the `?` had **no respelling at all**, so it reached generated Rust as the text `QuestionSized` — a `TokenKind`'s own Debug name. `token_text` is complete as of leaf 1 and `respells_every_operator_the_lexer_produces` asks the lexer rather than a second table |
| A bound between two lifetimes | `SUGARED` | `examples/binder.vlt.md`'s binder clauses — 4.0 (#523): the signature's `where`, `&'a str -> &'b str -> usize where 'b: 'a`. In 3.x, still building until #523: a `given <'a, 'b: 'a>` or a signature `where 'a: 'b` carries it verbatim. Through `=>` it is unreachable, because the clause has one trait slot and a lifetime bound has a lifetime on both sides |
| Const generic parameters | `SUGARED` | `examples/binder.vlt.md`'s `first_of`, `crates/voltaic-cli/tests/run/const_generic_synthesis.vlt.md` — 4.0 (#523, doc 141 §13 Q6): an `ALL_CAPS` array length that names no constant in scope is synthesized as a `const N: usize` parameter, `[u8; N] -> u8`. In 3.x, still building until #523: `given <const N: usize> [u8; N]`. Synthesis cannot reach it because `type_vars` scans lowercase words in verbatim type text without distinguishing a type position from an array's length position, so the `n` in `[u8; n]` became a **type** parameter and `fn first_of<N>(xs: [u8; N])` used a type as a value (`E0423`) |
| Higher-ranked bounds `for<'a>` | `SUGARED` | `examples/binder.vlt.md`'s `trimmed` — `where for<'a> F: Fn(&'a str) -> &'a str`. Synthesis was worse than absent here: it excludes only `dyn`, `impl`, `mut` and `as`, so `for` and `fn` both became type parameters — `fn calls<'a, FOR, FN>(f: FOR<'a> FN(&'a str) -> &'a str)`, `E0109` and `E0618` |
| Associated types and constants | `SUGARED` | `examples/class.vlt.md` — a `class` declares `type Item`, and a type defines it with `type Item Square = f64`, the type verbatim and the implementing type after the name, as a receiver pattern names it (plan 98, regraded 2026-12-07 from the `instance` header's `type Item = f64`, which an `instance` that keeps its header still writes); `type Pair<T> Square = (T, T)` carries a generic associated type's parameters as Rust spells them, and a `-- \|` doc above either reaches the `impl` (heimdall gap G24). An associated `const` keeps its `pub`, its doc and its attributes: `pub const CORNERS Square : u32 = 4` is `pub const CORNERS: u32 = 4;` in `Square`'s inherent impl (G25), and `SIDES Square = 4` fills a class's constant, its type the class's, once per type (the `const` keyword a requirement and an inherent constant keep is their 4.0 spelling, doc 140 §10.8) |
| Associated functions | `SUGARED` | `examples/receiver.vlt.md` — a member with no receiver in its first position has none, which is how Rust spells one too: `start : u32 -> Self` is `fn start(__vlt_a0: u32) -> Self`, called `Counter.start 3`. Plan 67 leaf 4; the construct existed before the row and had no witness |
| Units of measure | `SUGARED` | `examples/units.vlt.md` and `examples/units_ascii.vlt.md` — #141. `unit m` declares a base unit and `unit N = kg·m/s²` a derived one; `unit` is read by lookahead at the left margin, like `infixl`, not as a keyword. A quantity is `9.81 m/s²` and a type `f64 m/s`; `m/s^2` and `kg*m` are the ASCII spellings, the two may be mixed, a unit is written without spaces, and everything after a `/` is the denominator. Each dimension becomes one `#[repr(transparent)] pub struct MPerS2<T>(pub T)` named by its canonical form (numerator units, then denominator units, each in declaration order, powers combined), so equivalent spellings are one type. Each gets `+`, `-`, unary `-`, scaling by its number type, and the compound assignments; `*` and `/` between two units are generated only when the result is a dimension the file declares or names. A mismatch is rustc's `E0308` against the `.vlt`, and the IR is plain `f64` arithmetic (`benchmarks/pairs/units.vlt.md`). Units are per file |

## Examples

One program per construct, as cited by the rows above first.

### `examples/destructuring.vlt.md`

```voltaic
data Point
  x     i32
  y     i32
  label String

data Shape
  = Circle
    radius i32
  | Rect
    w i32
    h i32

sum_pair : (i32, i32) -> i32
sum_pair p =
  (a, b) = p
  a + b

inner_sum : (i32, (i32, i32)) -> i32
inner_sum p =
  (a, (b, c)) = p
  a + b + c

ends : [i32; 5] -> i32
ends row =
  [first, .., last] = row
  first * 10 + last

tail_len : [i32; 5] -> usize
tail_len row =
  [_head, rest @ ..] = row
  rest.len!

origin_label : &Point -> i32
origin_label p =
  | p is Point { x = 0, y, .. } = *y
  | p is Point { x, y = 0, .. } = *x
  | p is Point { x, y, .. }     = *x + *y

label_of : &Point -> &String
label_of p =
  Point {
    label,
    ..
  } = p
  label

area : &Shape -> i32
area s =
  | s is Circle { radius } = 3 * *radius * *radius
  | s is Rect { w, h }     = *w * *h

describe : &Shape -> i32
describe s =
  | s is whole @ Rect { w, h } = *w + *h + area whole
  | s is other                 = area other

first_of : (i32, i32) -> i32
first_of (a, _) = a

has_origin : &Option Point -> bool
has_origin o =
  | o is Some (Point { x = 0, y = 0, .. }) = true
  | _                                      = false

main =
  print "{(sum_pair (3, 4))}"
  print "{(inner_sum (1, (2, 3)))}"
  print "{(ends ([1, 2, 3, 4, 5]))}"
  print "{(tail_len ([9, 2, 3, 4, 5]))}"
  p = Point x: 0 y: 7 label: "o".to_string!
  print "{(origin_label p)}"
  print "{(label_of p)}"
  print "{(area (&Circle radius: 2))}"
  print "{(area (&Rect w: 3 h: 4))}"
  print "{(describe (&Rect w: 3 h: 4))}"
  print "{(first_of (8, 9))}"
  print "{(has_origin (&None))}"
```

### `examples/arrays.vlt.md`

```voltaic
zeros : [u8; 4]
zeros = [0u8; 4]

WIDTH : usize = 3

row : [i32; 3]
row = [7; WIDTH]

growable : Vec i32
growable = [1, 2, 3] : Vec i32

grid : [[u8; 2]; 2]
grid = [[1u8; 2]; 2]

lists : Vec [u8; 2]
lists = [[0u8; 2], [1u8; 2]] : Vec [u8; 2]

total : usize
total = (zeros!).len! + (row!).len! + (growable!).len!

drained : Vec u32 -> Vec u32
drained v =
  w = v
  (w.drain (..)).collect!

main =
  print "{(.len (zeros!))}"
  first = (row!)[0]
  print "{first}"
  print "{(.len (growable!))}"
  print "{(grid!)[1][0]}"
  print "{(.len (lists!))}"
  print "{(total!)}"
  kept = drained $ (1..4).collect!
  print "{(.len kept)}"
```

### `examples/function_pointer.vlt.md`

```voltaic
data Op
  f    (t -> t)
  seed t

data Strategy
  = Fold (i32 -> i32 -> i32)
  | Keep

twice : i32 -> i32
twice n = n * 2

add : i32 -> i32 -> i32
add a b = a + b

applied : Op i32 -> i32
applied op = (op.f) op.seed

folded : Strategy -> i32 -> i32 -> i32
folded s a b =
  | s is Fold f = f a b
  | s is Keep   = a

lifted : i32 -> fn (i32 -> i32) -> i32
lifted x g = g x

main =
  op = Op f: twice seed: 21
  print "{(applied op)}"
  print "{(folded (Fold add) 2 3)}"
  print "{(folded Keep 2 3)}"
  print "{(lifted 4 twice)}"
```

### `examples/units.vlt.md`

```voltaic
unit m
unit s
unit kg
unit N = kg·m/s²

speed : f64 m -> f64 s -> f64 m/s
speed d t = d / t

fall : f64 s -> f64 m
fall t = 9.81 m/s² * t * t / 2.0

force : f64 kg -> f64 m/s² -> f64 N
force mass a = mass * a

main =
  v = speed (100.0 m) (9.58 s)
  print "{v.0}"
  d = fall (2.0 s)
  print "{d.0}"
  f = force (70.0 kg) (9.81 m/s²)
  print "{f.0}"
```

Also cited above, and shown in the section that cites it first: `examples/generic.vlt.md` (section `items`), `examples/class.vlt.md` (section `items`), `examples/receiver.vlt.md` (section `items`), `examples/reachability.vlt.md` (section `lexical-structure`), `examples/strings.vlt.md` (section `lexical-structure`), `examples/binder.vlt.md` (section `items`).
