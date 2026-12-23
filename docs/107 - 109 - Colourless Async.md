# 107 — Plan 109: Colourless async

Industrial/voltaic#152. A function whose `async` effect comes only from a callback is written
once. Lattice instantiates its effect variable at each call site, and the driver writes a sync
copy and an `async` copy, the way plan 105 writes one copy per constructor. No executor is
involved and no crate is named. The idea is Zig's colourless async, Koka's effect
polymorphism and Rust's keyword-generics initiative; Rust's own answer today is to ship the
same logic twice, `foo` and `foo_async`, and this row writes the second one.

## 1. Rulings this plan implements

| Date | Ruling | Where it lands |
|---|---|---|
| 2026-12-12, triage 1 | Async recursion is **refused**, with a diagnostic that names `Box::pin`. Voltaic inserts no allocation the author did not write | §5, `VLT0706` |
| 2026-12-12, triage 2 | A caller reaches the async copy by **marking the call** with the await mark. An unmarked call whose instantiated row contains `async` is a diagnostic, which keeps #28 Q5's "no implicit await" | §4, `VLT0707` |
| 2026-12-12, triage 3 | The sync copy keeps the author's name (`retry`); the async copy is `retry_async`, not `__vlt_…`, because both are published API. A collision with an existing name is a diagnostic | §3, `VLT0708` |

**The await mark is `<-`.** `await` is not a Voltaic keyword (`docs/GRAMMAR.md`'s raw
identifier row); the spelling a program has for "await this" is `x <- f`, doc 30's bind, and
`<- f` for an effect-only call, both lowered to `f.await` (`examples/async.vlt.md`). Ruling 2's "marking the call with `await`" is therefore `<-`, and no syntax is
added. That is also why this row lands in generation 2: the seed reads every construct it
uses.

## 2. When a function is colourless

```voltaic
retry : u32 -> (u32 -> Result u64 String) -> Result u64 String
retry attempts op =
  mut tried = 0
  loop
    got <- op tried
    | got.is_ok () || tried + 1 >= attempts =
      break got
    tried += 1
```

A top-level function is colourless when all of these hold:

- it has a written signature (every parameter and the return type) and no `async` marker;
- a parameter is an arrow type, so it carries an effect variable (#28 leaf 5);
- its body awaits, with `<-`, a call whose row holds one of its own effect variables: a call
  of the callback itself, or a call that passes the callback on to another colourless
  function.

`voltaic sig` prints `retry : u32 -> (u32 -> Result<u64, String> ! e) -> Result<u64, String> ! … + e`.

### 2.1 What changed in Lattice

Two things, both in `voltaic-lattice`, and both about rows only:

- **An await whose operand's row holds an effect variable adds no `async`.** Before this row
  `<- e` always joined `async`. Now `infer_row::awaited` joins it only when the operand's row
  is variable-free; when it holds a variable, the suspension is conditional on what the
  variable is instantiated with, so the row is the operand's row alone. A function that
  awaits something concrete is still `async`, and an `async`-marked function still is too.
- **A definition's first row already knows its written arrow parameters.** `raise::row_of`
  seeds the walk with a variable per written arrow parameter (`written_parameters`), the
  same variable `effect_parameters` gives it later, so the first estimate of `retry`'s row is
  `e` and not `async`. Rows only grow in the fixed point, so a wrong first `async` could never
  be taken back.

`infer_row::call_row` is the row of one call site with its callee's variables instantiated
by the arguments: the per-call-site instantiation leaf 5 already did inside `expr_row_with`,
exposed so the driver can ask it of a single call.

## 3. The two copies

`crates/voltaic-driver/vlt/colourless.vlt.md` runs after Lattice, beside plan 105's
specialiser. For each colourless function it builds both copies from the one declaration:

| | sync copy | async copy |
|---|---|---|
| name | `retry` (the author's) | `retry_async` |
| marker | none | `async fn` |
| callback type | `impl Fn(u32) -> Result<u64, String>` | `impl AsyncFn(u32) -> Result<u64, String>` |
| `got <- op tried` | `let got = op(tried);` (the mark is dropped) | `let got = op(tried).await;` |
| a callee that is colourless, passed the callback | its sync copy | its `_async` copy |

`AsyncFn` has been stable and in the prelude since Rust 1.85, and an `async fn` item or an
async closure both implement it, so the copy names nothing outside `core`. Both copies keep
the author's visibility.

**Which copies are written.** A `pub` function gets both, since both are its published API.
A private one gets the copies something reaches: the sync copy for a call whose row is
sync, the async copy for one whose row holds `async`, and the copies those copies reach in
turn. A private function nothing calls keeps its sync copy, so an unused function looks
exactly as it did. The async copy follows the sync copy in the `.vrs`, and only the first
copy carries the declaration's comments.

`VLT0708` refuses a colourless function whose `_async` name is already declared in the file.

## 4. Call sites

At a call of a colourless function, Lattice's instantiated row decides the copy: `retry 3
fetch`, with `fetch : u32 -> Result<u64, String> ! async`, has `async` in its row and calls
`retry_async`; `retry 3 flaky` does not and calls `retry`. The call must then be marked:

```voltaic
fetched : async Result u64 String
fetched =
  got <- retry 3 fetch
  got
```

An unmarked call whose row holds `async` is `VLT0707`, which names `<-` and names the copy:
`block_on (retry 3 fetch)` is refused, and `block_on (retry_async 3 fetch)` holds the future
as a value, as `examples/async.vlt.md` does with `double`. Inside a colourless function the same
rule covers the callback: a call of `op` that is not marked would call an `AsyncFn` without
awaiting it in the async copy, so it is `VLT0707` too.

## 5. Recursion

A colourless function that reaches itself with its own callback, directly or through other
colourless functions, would make its async copy a recursive `async fn`: a future that
contains itself, which Rust sizes only behind `Box::pin`. By ruling 1 that is `VLT0706`,
reported at the call that closes the cycle. Recursion that passes a fixed sync function is not
async recursion and is untouched. The fix the diagnostic offers is a loop, or writing the
function `async` by hand and boxing the recursive call, which is then the author's allocation.

## 6. Not in this row

- **Methods and instance members.** Only top-level functions are split; a member awaiting
  its callback is emitted as before. A method's receiver shifts the variable's index and the
  `impl` block would need both copies side by side, which no fixture needs yet.
- **Unwritten signatures.** The callback's type has to be written to spell `impl AsyncFn`.
- **Lambdas as the async argument.** Voltaic has no async closure literal, so the async
  argument is a named `async` function. A lambda argument's row is its body's row, as
  leaf 5 decided, so a lambda that awaits nothing reaches the sync copy.
- **The sidecar.** `retry`'s `.vlt.sig` line is `… ! e`, which states both copies; no
  separate `retry_async` line is written, because a judgement is per definition and the async
  copy has no definition of its own in the `.vlt`.
- **Code size.** #83's copy-size report counts plan 105's `__vlt_` copies; the async copy is
  one more function of the same size as the sync one, and is not added to that report here.

## 7. Evidence

- `examples/colourless.vlt.md` uses one `retry` with a sync and an async callback and a
  colourless `doubled` that passes its callback on; `tests/golden/colourless.vrs` is the
  emitted Rust, and `examples/colourless.stdout` is the run, through a nine-line executor in
  the example itself.
- `benchmarks/pairs/colourless_sync` and `colourless_async`: each copy compiles to **the same
  optimised LLVM IR** as its hand-written twin (`zero_cost.rs`). The async pair drives the copy
  with the executor so the state machine is inlined into the function compared. The probe now
  compiles with `--edition=2021`, because edition 2015, rustc's default, has no `async fn`.
- `crates/voltaic-cli/tests/ui/colourless_{unawaited,parameter,recursion,collision}.vlt` are
  `VLT0707` (a call and a callback), `VLT0706` and `VLT0708`.
- `crates/voltaic-cli/tests/colourless.rs` asserts the generated code names nothing outside
  `core` and the program: no executor and no crate.
- `crates/voltaic-lattice/tests/rows/colourless.vlt.md`: `retry` reads `e` and not `async`, an
  awaited concrete future still reads `async`, and a caller's row is the instantiated one.
