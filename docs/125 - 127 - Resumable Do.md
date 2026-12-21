# 125 — Plan 127: Resumable `do`

Industrial/voltaic#54. Under a `resumable` lowering a `do` block is emitted as a state
`enum` with one variant per bind, each holding the values live at that bind, and a `step`
method that runs the block from one bind to the next. A running block is then data: it can
be stored, moved and resumed, because it is an ordinary Rust value whose derives the author
chooses. Nothing is boxed, no executor or runtime is named, and nothing is cloned.

## 1. The owner's rulings (2026-12-12)

Every recommendation of the 2026-12-06 triage and its 2026-12-12 update was accepted.

| | Ruling | Where it lands |
|---|---|---|
| 1 | **Admit it narrowly.** A state is a plain enum, each state is resumed at most once by moving it into `step`, and there are no multi-shot continuations and no handler syntax. `docs/DECLINED.md`'s row stays and gains a note naming the distinction | §2, `DECLINED.md` |
| 2 | **Borrows across a bind extend `VLT0134`**: a value whose written or Lattice-solved type is a reference and that is live across a bind is refused | §4 |
| 3 | **Control flow.** Branches and loops over a collection are in scope; a `loop` with a bind inside is refused | §3 |
| 4 | **Serialisation is the author's.** The derives are listed on the lowering attribute and copied as text; no dependency is implied | §2 |
| 5 | **Build identity** is #55's definition hash, carried as `__VLT_SHAPE` | §5 |
| 6 | **Spelling.** A `resumable` form of `@voltaic::lowering`, extending the vocabulary #51 extended with `lift` | §2 |

## 2. The surface and what it emits

```voltaic
@voltaic::lowering resumable derives = "Clone Copy Debug PartialEq"
instance Monad Checkout
  pure a = a

  bind m f = f m

checkout : u64 -> [u64; 3] -> Checkout u64
checkout count extras = do
  base <- price count
  total : u64 = base + 1
  …
  pure (rounded + base)
```

`resumable` takes one optional modifier, `derives = "<traits>"`, written once, whose words
become the enum's `#[derive(…)]`. Its `bind` must read exactly `bind m f = f m`, the applied
shape `parameter` also uses: under this lowering a row's expression is an ordinary value and
the bind is the step boundary. Any other shape is `VLT0131`, as for every other form.

The one function whose declared return type is `Checkout a` and whose whole body is a `do`
becomes:

- `pub enum Checkout` with a variant `__vlt_at<N> { … }` per state and `Done(a)`. The enum
  carries `#[allow(non_camel_case_types)]`, because its variants are generated names;
- `impl Checkout { pub const __VLT_SHAPE: u64 = …; }` (§5);
- `impl Checkout { pub fn step(self) -> Self }`, which matches the state, runs to the next
  bind and returns the state after it, or `Done` with the block's value. `Done` steps to
  itself;
- the function itself, now returning `Checkout`: the first state, holding its parameters.

A driver is the author's: `| state is Checkout::Done v = …`, `state := state.step ()`.
`crates/voltaic-cli/tests/run/resumable_do.vlt` stops after every step, copies the state out
as bytes and back, and resumes the copy; every stop gives the same answer as running
straight through. The type is written `Checkout` bare anywhere but the function's own
signature, since only that one carries the element.

Each constructor names one enum, so a second function returning `Checkout a` with a `do`
is `VLT0186`. A `do` at the instance anywhere else, or an explicit `bind` at it, is
`VLT0186` too.

## 3. States and control flow

`crates/voltaic-driver/vlt/resumable.vlt` is the whole lowering. Before Lattice runs,
`prepare` rewrites each row `x <- e` of such a `do` (at the block, in an `if` branch or a
loop body) into the binding `x = e`, and records its span as a checkpoint. Lattice then
solves `x` as it solves any binding, which is where a state field's type comes from (§4).
After solving, `lower` walks the block once:

- **A checkpoint** ends the current state: the row runs, and the step returns the next
  state, holding every value bound so far that is named after it.
- **An `if` whose branches bind** (a ladder is an `if` chain by this point) gets a *join*
  state for the rows after it; each branch runs into the join. An `if` that ends the block
  instead gives the block's value from each branch, so it needs an `else`.
- **A cursor loop over a collection** — `mut c = xs.into_iter ()` then a `loop` opening
  with `Some x = c.next () else break`, which the parser already reads as a `for` — whose
  body binds becomes a *head* state holding the collection and an index,
  `__vlt_items_<N>` and `__vlt_index_<N>`. The head reads `x = items[index]` while the index
  is in range and runs into the join otherwise; the body's last state returns to the head
  with the index advanced. The collection must be a name bound in the block or the
  function, whose type is a `Vec` or an array. The element is moved out by index, so rustc
  requires it to be `Copy`; a non-`Copy` element is rustc's error, as it would be by hand.
- **A bare `loop` with a bind inside** is `VLT0187`: its states would not be a finite list.
- **A bind anywhere else** — in a binding's value, a closure, a `case` arm — has no variant
  to resume at, and is `VLT0186`.

The state graph is therefore finite and first-order: one variant per bind, per join and per
loop head. A `mut` value live across a bind is rebound `mut` at the start of each state
that holds it (`step` carries `#[allow(unused_mut)]` for the states that do not change it).

Liveness is a forward scan, not mode inference: a value is live at a state if any later row,
or the state it runs into, names it, including inside a format string's `{name}`. The scan
overapproximates (a shadowed name counts as live), which costs a field and never a wrong
program.

## 4. What a stored state cannot hold

A field's type is written in the Rust, so every value live across a bind needs one:
a written type, a parameter's type, or what Lattice solved for its binding. An unsolved one
is `VLT0188`, asking for an ascription (`tests/ui/resumable_unsolved.vlt`). This is Lattice
computing what the emitter writes down, not a check of the program.

A value whose type is a reference (`&T`, `&mut T`, written or solved) and that is live
across a bind is `VLT0134` (`tests/ui/resumable_borrow.vlt`), ruling 2: a stored state
cannot hold a borrow, and Voltaic never clones one. #78's rule for `closure, static` only
had to protect a `'static` continuation, which is why it looks at written types alone; a
stored state is stricter.

## 5. Build identity

`__VLT_SHAPE` is the first 64 bits of the BLAKE3 hash of the function's normalised text,
taken before it is rewritten, using `voltaic hash`'s normalisation (#55,
`crate::hash::item_text`): renaming a local, reformatting or a comment leave it unchanged.
A stored state whose shape differs from the running build's was made by a different block,
and what to do with it is the author's decision, exactly as with any serialised value.
Slice 1 hashes the definition alone; folding in the hashes of what it calls, as
`voltaic hash` does, is left for when a fixture needs it.

## 6. Cost

A step is one `match` over the state and the rows of that state: no allocation, no dynamic
dispatch. Against the closure lowering it moves the live values into and out of the enum
once per bind, which is the price of the state being a value. No benchmark pair is in this
slice; `voltaic-bench`'s pairs are a separate leaf.

## 7. Codes

| Code | Meaning |
|---|---|
| `VLT0186` | a resumable `do` outside the admitted shape: a bind nested in an expression, a second enum for one constructor, a `do` that is not a function's whole body, an explicit `bind`, a loop over something other than a named collection |
| `VLT0187` | a bind inside a bare `loop` |
| `VLT0188` | a value live across a bind whose type Lattice did not solve |
| `VLT0134` | a borrow live across a bind (extended) |

## 8. What is not in this slice

- One-shot user-effect handlers over this enum are #549.
- A `do` whose rows call another resumable function is not nested: the inner function
  returns its own enum, so the row's value is that enum, not its result.
- Rows in statement form (`bind m f = f m?`) are not admitted: `step` returns the next
  state, so there is no `Result` for a `?` to leave through.
