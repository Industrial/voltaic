# Benchmarks

Plan 44 (`docs/38 - 44 - Zero-cost Benchmarks.md`) leaf 2. Regenerate with:

```bash
cargo run -p voltaic-bench
```

## What is here, and what is not

**The zero-cost claim is not in this document.** It is asserted in the gate, as identical optimised LLVM IR, by `crates/voltaic-bench/tests/zero_cost.rs`. §1.2 explains why it is not a timing: a timing assertion is a flaky gate, and three rows of this project have already written *unexplained* into their results because a gate failed for a load-dependent reason.

What *is* here is the measurement that cannot be made exact — how fast transpiling is. It is **reported, not asserted**, for the same reason, and because a threshold would encode one machine's speed into the repository.

## Machine

AMD Ryzen 9 7950X 16-Core Processor, debug build

## Methodology

- Each source is transpiled **200 times**, after one discarded warm run.
- *Transpile* means parse and emit — not `voltaic build`, which also writes a file and consults a cache, so timing it would time the filesystem.
- The figure per file is the **mean**; the total is the sum of the means.
- Timed with `std::time::Instant`. §1.1 measured that neither `hyperfine` nor `criterion` is available or pinned, and §6 declines to add one: a number reported to three significant figures does not need a statistics library.
- `examples/lexical.vlt` is excluded, and only here — it does not parse, so transpiling it measures the error path. Every other sweep in the repository includes it deliberately.

## Throughput

57 files, 161117 bytes, 33.190 ms total — **4.9 MB/s**.

| File | Bytes | Mean |
|---|---:|---:|
| `control.vlt` | 12467 | 2236.1 µs |
| `fallible.vlt` | 6947 | 1432.1 µs |
| `destructuring.vlt` | 4036 | 1195.1 µs |
| `draw_condition.vlt` | 4740 | 975.7 µs |
| `receiver.vlt` | 3921 | 965.5 µs |
| `template.vlt` | 3512 | 935.7 µs |
| `binder.vlt` | 4494 | 919.7 µs |
| `class.vlt` | 2989 | 908.5 µs |
| `optic.vlt` | 4343 | 905.2 µs |
| `async.vlt` | 3861 | 837.2 µs |
| `compose.vlt` | 3826 | 826.2 µs |
| `strings.vlt` | 4038 | 745.8 µs |
| `wheres.vlt` | 3979 | 740.4 µs |
| `generic.vlt` | 3799 | 725.5 µs |
| `bind.vlt` | 4042 | 719.7 µs |
| `receiver_first.vlt` | 4523 | 718.4 µs |
| `case.vlt` | 2301 | 698.9 µs |
| `arrays.vlt` | 2567 | 692.2 µs |
| `currying.vlt` | 3605 | 672.7 µs |
| `hole.vlt` | 4254 | 670.6 µs |
| `ascription.vlt` | 3317 | 654.0 µs |
| `else_tail.vlt` | 2382 | 638.0 µs |
| `ladder.vlt` | 2588 | 633.8 µs |
| `reachability.vlt` | 3448 | 565.8 µs |
| `attributes.vlt` | 3934 | 550.4 µs |
| `error_data.vlt` | 2442 | 540.2 µs |
| `section.vlt` | 2456 | 537.7 µs |
| `derives.vlt` | 2340 | 518.3 µs |
| `juxtaposed.vlt` | 2099 | 511.6 µs |
| `synonym.vlt` | 2961 | 496.6 µs |
| `module.vlt` | 2295 | 491.9 µs |
| `bindings.vlt` | 2826 | 491.5 µs |
| `data.vlt` | 3079 | 485.1 µs |
| `application.vlt` | 3012 | 484.8 µs |
| `dot_resolution.vlt` | 2838 | 483.9 µs |
| `macros.vlt` | 4016 | 481.9 µs |
| `guards.vlt` | 1431 | 477.3 µs |
| `local.vlt` | 2346 | 456.9 µs |
| `operator.vlt` | 2458 | 447.2 µs |
| `errors.vlt` | 1864 | 444.8 µs |
| `function_pointer.vlt` | 1433 | 432.6 µs |
| `comprehension.vlt` | 1837 | 417.5 µs |
| `visibility.vlt` | 1826 | 392.6 µs |
| `expressions.vlt` | 1619 | 371.0 µs |
| `rows.vlt` | 1585 | 366.2 µs |
| `record.vlt` | 1047 | 316.5 µs |
| `testing.vlt` | 1044 | 301.9 µs |
| `constants.vlt` | 1878 | 279.7 µs |
| `coalesce.vlt` | 1303 | 249.8 µs |
| `unsafe_class.vlt` | 898 | 247.3 µs |
| `macro_bodies.vlt` | 1339 | 237.3 µs |
| `keyword_members.vlt` | 580 | 172.9 µs |
| `extern_export.vlt` | 765 | 160.3 µs |
| `inferred.vlt` | 1010 | 149.5 µs |
| `phase1.vlt` | 242 | 88.4 µs |
| `comments.vlt` | 257 | 57.2 µs |
| `hello.vlt` | 78 | 36.1 µs |

## Refinements

Plan 97 (`docs/95 - 97 - Refinements.md`) leaf 3, and doc 88 §4.2's two thresholds, over the 5 programs in `tests/refine/` with the pinned solver (`docs/COMPILER.md` §6). Reported, not asserted. The compiler's own crates and `examples/` hold no refinement, so for them the stage asks nothing and costs nothing.

| Measure | Value | Threshold |
|---|---:|---|
| transpile, sum of means | 1.410 ms | |
| cold solve (10 queries, empty cache) | 8.6 ms | |
| cold solve / transpile | **6×** | 10× is a design failure |
| warm solve (all remembered) | 0.391 ms, 0.3× transpile | |
| hit rate, warm rebuild | 100% | |
| hit rate after editing one literal (`[4, 5, 6]` to `[4, 5, 6, 7]`), 2 asked | **80%** | below 80% means the context hash is too fine |

Every query of a build goes to one Z3 process, each between `(push)` and `(pop)` (#247), so a build pays Z3's startup (`docs/COMPILER.md` §6) once rather than once per query; doc 95 §10.12 records the measurement.

## Watch latency

**Not measured, and the reason is worth more than a number would be.**

Plan 09's watcher rebuilds on a filesystem event, so its latency is `notify`'s delivery plus a transpile plus a write. The transpile is the column above — tens of microseconds — and the other two are the filesystem's, which is not Voltaic's claim to make.

Measuring the whole thing would produce a number dominated by `notify`'s debounce and the page cache, reported as though it described the compiler. That is the failure mode plan 44 §1.4's *losses reported* discipline exists to prevent, so this section reports the loss instead: **the row did not measure what its register cell asked for**, because the measurement would have been misleading. The successor is whoever wants an end-to-end figure and is willing to name the filesystem in it.
