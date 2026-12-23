# 108 — Plan 110: Safe data parallelism

Industrial/voltaic#154. `par [f x | x in xs]` runs a list comprehension's body on several
threads and returns the list the sequential comprehension would, in the same order. It lowers
to `std::thread::scope`, so the generated Rust names nothing outside `std` and needs no
runtime crate. A body is admitted only when its effect row holds nothing but `panic`, so the
construct is safe by construction rather than by review. The idea is Haskell's `par` and
Rayon's `par_iter().map(…).collect()`, cut down to what `std` alone can lower.

## 1. Rulings this plan implements

| Date | Ruling | Where it lands |
|---|---|---|
| 2026-12-12, triage 1 | `par` falls under neither *An executor* nor *Concurrent-await construct* in `docs/DECLINED.md`: `std::thread::scope` is `std`, blocks, and needs no runtime and no `async`. A dated note under *An executor* states the limit: OS threads only, no `async` in the body | `docs/DECLINED.md` |
| 2026-12-12, triage 2 | The body's row may hold only `panic`; `mut`, `io`, `async` and `fail` are refused. `Send` and `Sync` are rustc's | §3 |
| 2026-12-12, triage 3 | A worker's panic is re-raised with `std::panic::resume_unwind` and its original payload, not `.join ().unwrap ()`, and the caller's row gains `panic` | §2, §3 |
| 2026-12-12, triage 4 | Chunks are sized by `available_parallelism ()`, falling back to 1, with no minimum chunk size and no override in v1. A nested `par` is allowed and oversubscribes | §2, §5 |
| 2026-12-12, triage 5 | `par` is a contextual word directly before a list comprehension (lookahead `par [`, as `over` looks ahead). v1 covers `[…]` only, not #314's set and map brackets | §4 |

## 2. The lowering

`crates/voltaic-emit/vlt/control.vlt.md`'s `emit_parallel` writes, for
`par [square n | n in xs]`:

```rust
{
    let __vlt_items: Vec<_> = xs.into_iter().collect();
    let __vlt_threads = std::thread::available_parallelism().map_or(1, usize::from);
    let __vlt_size = __vlt_items.len().div_ceil(__vlt_threads).max(1);
    let mut __vlt_rest = __vlt_items.into_iter();
    std::thread::scope(|__vlt_scope| {
        let mut __vlt_workers = Vec::new();
        loop {
            let __vlt_part: Vec<_> = __vlt_rest.by_ref().take(__vlt_size).collect();
            if __vlt_part.is_empty() {
                break;
            }
            __vlt_workers.push(__vlt_scope.spawn(|| {
                let __vlt_done: Vec<_> = __vlt_part.into_iter().map(|n| square(n)).collect();
                __vlt_done
            }));
        }
        __vlt_workers
            .into_iter()
            .flat_map(|__vlt_worker| match __vlt_worker.join() {
                Ok(__vlt_done) => __vlt_done,
                Err(__vlt_panic) => std::panic::resume_unwind(__vlt_panic),
            })
            .collect()
    })
}
```

- **The first generator's source is evaluated once, on the calling thread**, and collected,
  so its length sizes the chunks. Each chunk is an owned `Vec`, so a worker's binder holds a
  value exactly as the sequential `xs.into_iter ()` gives it. The ticket's sketch used
  `xs.chunks (n)`, which hands out `&T`; that would change the binder's type between `[…]`
  and `par […]`.
- **The work per chunk is the sequential comprehension**, with the first generator's source
  replaced by `__vlt_part`. Guards and later generators run on the worker, as they would run
  per element. Two or more generators nest inside each chunk of the first.
- **Order** is the chunks' order, joined in turn and flattened: the result equals the
  sequential comprehension's. `examples/parallel.vlt.md` prints `true` for that comparison.
- **The spawned closure is not `move`.** It takes `__vlt_part` by value because
  `into_iter` consumes it, and borrows everything else the body names, which outlives the
  scope. A `move` closure would move a captured `Vec` into the first worker and fail on the
  second.
- **The block is `let` then `__vlt_done`** rather than a closure whose body is the chain,
  because rustfmt folds a single-expression closure onto one line when it fits, and the
  emitter's output must stay rustfmt-clean at every width. A `let` statement is the shape
  the emitter already lays out the way rustfmt does.
- **A panic** in a worker is caught by `join`, and `resume_unwind` re-raises the worker's own
  payload, so the message and a `catch_unwind` downcast see what the body panicked with.
  `.join ().unwrap ()` would panic a second time with *"called `Result::unwrap ()` on an
  `Err` value"*. `crates/voltaic-cli/tests/run/par_panic.vlt.md` prints each panic the hook
  sees, and sees one. If the re-raise leaves other workers running, `std::thread::scope`
  joins them before the unwind leaves the scope.

## 3. Admission

`crates/voltaic-driver/vlt/parallel.vlt.md` checks every `par` after Lattice has raised rows. The
body's row is `voltaic_lattice::parallel_body_row`: the element's, every guard's and every
generator source's after the first, with the table `raise_rows` uses (every definition's
row, the file's io imports, and the enclosing function's effect parameters). Anything other
than `panic` is `VLT0154`, which names the effects:

| Row holds | Refused because |
|---|---|
| `io` | workers would interleave their output, and order is the construct's promise |
| `mut …` | workers would write at once |
| `async` | the body would need an executor; OS threads only (§1 ruling 1) |
| `fail …` / `none` | stopping the other workers on the first failure is a design of its own |
| `diverge` | **this plan's own conservative choice**: a worker that may not return holds the scope open. Admitting it later loosens the rule without changing any accepted program |
| an effect variable | the body calls a function parameter, whose row is its caller's and not known where the `par` is written |

Two consequences of using Lattice's rows as they are, both conservative:

- A function whose own body assigns to a local has `mut <local>` in its row, so a call to it
  is refused although the local is not shared. `crates/voltaic-cli/tests/ui/par_mut.vlt.md` is
  that case.
- Since #153 a numeric recursion such as `halve (n / 2)` is not structural, so it diverges
  and is refused (`par_diverge.vlt`).

`par` adds `panic` to the row of the expression around it, so a function holding one is
reported by `voltaic sig --deny panic`.

## 4. The surface

`opens_a_par` in `crates/voltaic-parser/vlt/operand.vlt.md` reads `par` as the construct only when
the next token is `[`. Then a bracket form follows: a list comprehension sets
`Expr::Comprehension`'s new `parallel` field; a list literal, an array repeat, or a
comprehension with no generator is `VLT0154` at parse time. A function named `par` is still a
function and is applied to a list with `$`, `par $ [1, 2]`. `voltaic fmt` prints the word back.

The tree-sitter grammar is unchanged: `par [x | x in xs]` already parses as an identifier
beside a comprehension with no `ERROR`, and a `"par"` literal would turn every other `par`,
`y = par 3` for one, into an `ERROR`. Both `highlights.scm` files colour it by position, with
`#eq?`. Vim and VS Code colour the word everywhere, `from`'s disclosed cost
(`editors.rs`, `COLOURED_BUT_NOT_A_KEYWORD`).

## 5. Not done here

- A minimum chunk size and an author override: a bench pair has to justify either (§1
  ruling 4). A short list still starts one thread per chunk.
- **Nested `par` oversubscribes.** An inner `par` inside an outer body asks
  `available_parallelism ()` again, so `n` outer workers each start up to `n` inner ones.
  It is correct, and slower than one level would be.
- Set and map comprehensions (#314) under `par`.
- `fail` bodies with short-circuit across workers.
- A body that calls a function parameter. An effect-row bound on the parameter would admit
  it; that is #28's territory.

## 6. Gates

`examples/parallel.vlt.md` (golden and `.stdout`), five `tests/ui/par_*.vlt` refusals,
`tests/run/par_panic.vlt`, the tree-sitter corpus case
`tree-sitter-voltaic/test/corpus/parallel_comprehension.txt`, and the GRAMMAR row's witness in
`construct_coverage.rs`.
