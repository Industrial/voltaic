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
`crates/voltaic-cli/tests/run/resumable_do.vlt.md` stops after every step, copies the state out
as bytes and back, and resumes the copy; every stop gives the same answer as running
straight through. The type is written `Checkout` bare anywhere but the function's own
signature, since only that one carries the element.

Each constructor names one enum, so a second function returning `Checkout a` with a `do`
is `VLT0186`. A `do` at the instance anywhere else, or an explicit `bind` at it, is
`VLT0186` too.

## 3. States and control flow

`crates/voltaic-driver/vlt/resumable.vlt.md` is the whole lowering. Before Lattice runs,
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

### 3.1 A row that draws from another resumable function

`first <- quote count`, where `quote` is itself a function whose `do` is resumable, is
nested (`crates/voltaic-driver/vlt/nested.vlt.md` finds the row, `Machine::nest` lowers it).
The row gets a *holder* state whose fields are what the rows after it need plus
`__vlt_inner_<N>`, the inner function's own enum. Entering the row constructs the inner
block's first state; each outer `step` then takes one inner `step`, and when the inner
enum is `Done v` the outer block moves on with `v` bound to the row's name:

```rust
Order::__vlt_at7 { extras, __vlt_inner_7 } => match __vlt_inner_7 {
    Quote::Done(first) => Order::__vlt_at1 { extras, first },
    __vlt_running => Order::__vlt_at7 { extras, __vlt_inner_7: __vlt_running.step() },
},
```

So one outer step is always one bind of work, wherever the bind is written, and a stored
outer state carries a half-run inner block inside it as plain data.
`crates/voltaic-cli/tests/run/resumable_nested.vlt.md` stops after each of its 21 steps,
with an inner block mid-run at most of them and one drawn inside a loop, copies the state
through bytes and resumes the copy.

`prepare` ascribes the row's name the inner function's element type, so Lattice solves it
as the value and not as the enum. The row binds one name. A function that draws from
*itself* would be an enum holding itself, so it is `VLT0186`
(`tests/ui/resumable_self.vlt`) rather than rustc's *recursive type has infinite size* on
generated names; a cycle through two functions is left to rustc, which reports exactly
that. The inner enum's derives are the inner instance's: an outer `Copy` over an inner
enum that is not `Copy` is rustc's error.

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

`__VLT_SHAPE` is the first 64 bits of the function's definition hash, the one #55's
hashing computes (`crate::hash::hash_program`, doc 112): the BLAKE3 hash of
the definition's normalised text **and of the hashes of everything it refers to**, taken
transitively. Renaming a local, reformatting or a comment leave it unchanged. Editing the
block changes it, and so does editing a function the block calls, or one that function
calls: `step` runs those functions, so a block whose callee changed is not the block that
wrote the stored state. A definition the block does not reach leaves it alone.
`crates/voltaic-driver/tests/resumable_shape.rs` pins all three over four fixtures that
differ in one place each. A nested block (§3.1) refers to the inner function, so the outer
shape moves when the inner block does.

The hash covers the file being compiled. A callee in another file or a dependency enters
by its name only, as it does in a file hashed alone. A stored state whose shape differs
from the running build's was made by a different block, and what to do with it is the
author's decision, exactly as with any serialised value.

## 6. Cost

A step is one `match` over the state and the rows of that state: no allocation, no dynamic
dispatch. It moves the live values into and out of the enum once per bind, which is the
price of the state being a value.

`benchmarks/pairs/resumable_do` measures it against the only other way to hold a block
between two binds, the closure lowering over a deferred effect, where each continuation is
a boxed `FnOnce`. The two halves are different programs and are not gated as equal;
`the_resumable_step_allocates_nothing` (`crates/voltaic-bench/tests/zero_cost.rs`) asserts
the direction over the whole optimised module and prints the counts. Measured 2026-12-21,
rustc `-O`, a block of two binds driven to its end:

| | functions | allocation sites | indirect calls | lines of IR |
|---|---|---|---|---|
| `resumable`: enum and `step` | 1 | 0 | 0 | 44 |
| closures, boxed | 5 | 4 | 25 | 336 |

Driven straight through, the enum and its loop fold into the one function: the state
machine costs nothing when nobody stops it. These are counts from the IR, not timings, for
the reason `zero_cost.rs` gives: a timing gate is a flaky gate.

## 7. Codes

| Code | Meaning |
|---|---|
| `VLT0186` | a resumable `do` outside the admitted shape: a bind nested in an expression, a second enum for one constructor, a `do` that is not a function's whole body, an explicit `bind`, a loop over something other than a named collection, a row drawing from the function it is in |
| `VLT0187` | a bind inside a bare `loop` |
| `VLT0188` | a value live across a bind whose type Lattice did not solve |
| `VLT0134` | a borrow live across a bind (extended), and a suspension's request that is a borrow (§9) |
| `VLT0189` | a suspended frame resumed a second time (§9) |

## 8. What is not in this slice

- ~~One-shot user-effect handlers over this enum are #549.~~ Shipped: §9.
- A resumable function that draws from itself, directly or through another, has no
  finite state (§3.1).
- Rows in statement form (`bind m f = f m?`) are not admitted: `step` returns the next
  state, so there is no `Result` for a `?` to leave through.

## 9. One-shot effects (#549)

Industrial/voltaic#549, split out of #135. Doc 114 shipped the tail-resumptive half of user
effects: a handler is an `instance`, it answers at once, and the continuation is the rest of
the caller's own function. This section is the one-shot half: an operation **suspends** the
computation, the suspended frame is a value, and it is resumed exactly once. The owner's
ruling of 2026-12-20: the surface keyword is `resume`.

### 9.1 The surface

```voltaic
class Ask
  ask : &Self -> String -> u64

survey : u64 -> Survey u64
survey base = do
  years <- ask $ "age".to_string ()
  last <- ask $ "last".to_string ()
  pure $ base + years + last
```

- **An operation called in a row of a resumable `do` suspends.** `x <- op request`, where
  `op` is an operation of an effect class (doc 114 §2: a member of a parameterless class
  whose first parameter is the receiver), is not a call. The step ends there, the frame
  stores the request, and `x` is bound to the answer when the frame is resumed. The
  operation's signature gives both types: its one argument is the request, its result the
  answer. No handler instance is needed, and the function gains no capability parameter.
- **`resume frame answer`** moves the frame into the computation, binds the answer and runs
  to the next bind, returning the state reached. It is the method call
  `frame.resume(answer)`, and the word is read as a keyword only when it heads an
  application of two arguments in a file that has a resumable instance and no top-level
  function named `resume`, the rule doc 114 uses for an operation's name. So it costs no
  reserved word, and the formatter prints it as written.
- **`frame.pending ()`** is `Some request` while the frame waits for an answer.
- **The handler is the code that holds the frame.** It reads the request, answers now or
  after storing the frame for as long as it likes, and resumes once. It is not an
  `instance`: an instance member returns exactly once and at once, which is what makes it
  tail-resumptive by construction (doc 114 §5), so it has no way to hold a frame.

### 9.2 What it emits

A suspension is a checkpoint of §3 with one more field. For the block above the enum gains
`__vlt_at1 { base: u64, __vlt_request: String }`, and the `impl` gains two methods beside
`step`:

- `pub fn resume(self, __vlt_answer: u64) -> Self`, with one arm per waiting state, which
  binds the row's name to the answer and runs the rows after it. Any other state is
  returned as it is.
- `pub fn pending(&self) -> Option<&String>`.

`step` returns a waiting state as it is, so a driver steps while nothing is pending and
resumes when something is: `crates/voltaic-cli/tests/run/one_shot_effect.vlt.md` puts every
suspended frame on a shelf, takes it back off and resumes it. Nothing is boxed, and no
executor or crate is named. A class used only for its operations' signatures carries
`#[allow(dead_code)]`. The two existing lowerings and a resumable `do` with no suspension
emit the text they did before.

`crates/voltaic-driver/vlt/suspend.vlt.md` is the addition: `prepare` recognises the rows
(before Lattice runs, rewriting each to a binding ascribed with the answer's type, so the
row's name has a written type for its field), `lower` gives each a waiting state, and
`double_resumes` is §9.3.

One frame has one request type and one answer type, so the suspensions of one `do` call
operations of one shape; two shapes, or an operation that does not take exactly one
argument, are `VLT0186`. An effect with several operations of different types wants a
request `enum`, which is the author's to write.

### 9.3 Resuming twice: `VLT0189`

`resume` consumes its frame, and rustc already refuses a second use of a moved value. It
cannot refuse it when the state enum derives `Copy`: the second `resume` then runs on a
silent copy of the frame, which is exactly the multi-shot handler `docs/DECLINED.md`
declines, an implicit clone. So Voltaic reports it itself: a name given to `resume` twice
with no rebinding between is `VLT0189`, naming the decline
(`crates/voltaic-cli/tests/ui/resume_twice.vlt.md`).

The check is a walk of each function in order, in `suspend.vlt`: `resume name answer` marks
`name` spent, a binding or an assignment of the name clears it, the branches of an `if`, a
ladder or a `case` are walked apart and joined, and a loop body is walked twice so a frame
resumed on every turn without being rebound is caught. `state := resume state answer` is
therefore always accepted. It answers *resumed twice or not* for a name and nothing else:
a frame that escapes through a field, a call or a collection is not followed, and a frame
copied by the author's own `.clone ()` is the author's decision, as §1's ruling 1 says. It
is not a borrow checker, and it is the same kind of check as #144's `@linear`: one rustc
cannot make.

### 9.4 A borrow across a suspension: `VLT0134`

The ticket asked whether this is Lattice's diagnostic or rustc's. It is Voltaic's, and it
is §4's, unchanged: a suspension is a bind, so a value live across it is a field of the
frame, and a field whose written or solved type is a reference is `VLT0134`. Leaving it to
rustc would report a missing lifetime on a generated enum the author never wrote. One case
is new: the **request** is stored in the frame until `resume`, so an operation whose
argument is a reference is `VLT0134` too. `crates/voltaic-cli/tests/ui/suspend_borrow.vlt.md`
pins both.

### 9.5 What is not in this slice

- **Multi-shot** stays declined.
- **A handler written as an `instance` member that calls `resume`**, Koka's clause form. It
  needs the frame's type to be a parameter of the handler, and the frame here is the
  function's own enum.
- **A suspension outside a resumable `do`**, and **a function that calls a suspending
  function**: the inner function returns its own enum (§8).
- **`resume` with `$`**: the keyword is read with two juxtaposed arguments, so an answer
  that is an application is bracketed.
