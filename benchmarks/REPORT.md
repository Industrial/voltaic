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
- *Transpile* means parse, analyse and emit, as `voltaic build` does, with the refinement stage left out (the Refinements section times it on its own). The analysis is placed at `/`, outside any workspace, so it reads no sibling sidecars and the figure does not depend on the directory the bench is run from (#455) — not `voltaic build`, which also writes a file and consults a cache, so timing it would time the filesystem.
- The figure per file is the **mean**; the total is the sum of the means.
- Timed with `std::time::Instant`. §1.1 measured that neither `hyperfine` nor `criterion` is available or pinned, and §6 declines to add one: a number reported to three significant figures does not need a statistics library.
- `examples/lexical.vlt` is excluded, and only here — it does not parse, so transpiling it measures the error path. Every other sweep in the repository includes it deliberately.

## Throughput

70 files, 168244 bytes, 90.831 ms total — **1.9 MB/s**.

| File | Bytes | Mean |
|---|---:|---:|
| `specialised.vlt` | 2440 | 13354.0 µs |
| `control.vlt` | 13111 | 5248.9 µs |
| `fallible.vlt` | 7024 | 3499.9 µs |
| `destructuring.vlt` | 4012 | 2767.1 µs |
| `receiver.vlt` | 3811 | 2397.7 µs |
| `draw_condition.vlt` | 4727 | 2266.0 µs |
| `borrows.vlt` | 1074 | 1897.8 µs |
| `compose.vlt` | 2365 | 1757.8 µs |
| `generic.vlt` | 3772 | 1731.8 µs |
| `async.vlt` | 3864 | 1625.3 µs |
| `class.vlt` | 2972 | 1610.7 µs |
| `binder.vlt` | 4477 | 1589.9 µs |
| `optic.vlt` | 4263 | 1576.9 µs |
| `ladder.vlt` | 2575 | 1496.8 µs |
| `propagate.vlt` | 903 | 1442.4 µs |
| `strings.vlt` | 4027 | 1436.2 µs |
| `currying.vlt` | 3573 | 1415.4 µs |
| `ascription.vlt` | 3257 | 1415.0 µs |
| `wheres.vlt` | 3977 | 1413.8 µs |
| `else_tail.vlt` | 2538 | 1375.7 µs |
| `hole.vlt` | 4190 | 1352.5 µs |
| `receiver_first.vlt` | 4515 | 1322.1 µs |
| `receiver_patterns.vlt` | 837 | 1315.4 µs |
| `bind.vlt` | 4002 | 1290.8 µs |
| `case.vlt` | 2545 | 1263.2 µs |
| `arrays.vlt` | 2554 | 1253.1 µs |
| `function_pointer.vlt` | 1427 | 1172.3 µs |
| `attributes.vlt` | 4314 | 1170.9 µs |
| `juxtaposed_types.vlt` | 1072 | 1143.5 µs |
| `guards.vlt` | 1420 | 1128.1 µs |
| `dot_resolution.vlt` | 2767 | 1074.5 µs |
| `reachability.vlt` | 3438 | 1002.7 µs |
| `juxtaposed.vlt` | 2082 | 991.0 µs |
| `synonym.vlt` | 2935 | 961.2 µs |
| `bindings.vlt` | 2814 | 935.4 µs |
| `application.vlt` | 2987 | 934.2 µs |
| `error_data.vlt` | 2424 | 932.2 µs |
| `section.vlt` | 2420 | 926.6 µs |
| `rows.vlt` | 1543 | 919.1 µs |
| `data.vlt` | 3055 | 898.9 µs |
| `module.vlt` | 2242 | 893.1 µs |
| `operator.vlt` | 2421 | 888.2 µs |
| `else_must.vlt` | 695 | 856.2 µs |
| `errors.vlt` | 1874 | 826.0 µs |
| `cast.vlt` | 687 | 794.8 µs |
| `visibility.vlt` | 1790 | 791.6 µs |
| `members_under_type.vlt` | 642 | 785.2 µs |
| `members_receiver_twin.vlt` | 522 | 777.9 µs |
| `derives.vlt` | 2291 | 768.7 µs |
| `macros.vlt` | 4028 | 747.4 µs |
| `comprehension.vlt` | 1967 | 717.8 µs |
| `local.vlt` | 2310 | 695.3 µs |
| `expressions.vlt` | 1609 | 688.9 µs |
| `testing.vlt` | 1041 | 675.5 µs |
| `inferred.vlt` | 1009 | 563.4 µs |
| `class_self_receiver.vlt` | 493 | 557.1 µs |
| `coalesce.vlt` | 1328 | 543.9 µs |
| `or_pattern.vlt` | 652 | 539.2 µs |
| `constants.vlt` | 1867 | 526.2 µs |
| `record.vlt` | 1026 | 516.9 µs |
| `ref_pattern.vlt` | 535 | 478.4 µs |
| `unsafe_class.vlt` | 885 | 457.9 µs |
| `raw_borrow.vlt` | 544 | 400.8 µs |
| `macro_bodies.vlt` | 1345 | 393.0 µs |
| `dot_chain.vlt` | 423 | 392.6 µs |
| `extern_export.vlt` | 757 | 380.9 µs |
| `keyword_members.vlt` | 582 | 357.8 µs |
| `phase1.vlt` | 241 | 233.9 µs |
| `comments.vlt` | 257 | 150.8 µs |
| `hello.vlt` | 78 | 125.0 µs |

## Refinements

Plan 97 (`docs/95 - 97 - Refinements.md`) leaf 3, and doc 88 §4.2's two thresholds, over the 6 programs in `tests/refine/` with the pinned solver (`docs/COMPILER.md` §6). Reported, not asserted. The compiler's own crates and `examples/` hold no refinement, so for them the stage asks nothing and costs nothing.

| Measure | Value | Threshold |
|---|---:|---|
| transpile, sum of means | 2.721 ms | |
| cold solve (10 queries, empty cache) | 9.5 ms | |
| cold solve / transpile | **3×** | 10× is a design failure |
| warm solve (all remembered) | 0.451 ms, 0.2× transpile | |
| hit rate, warm rebuild | 100% | |
| hit rate after editing one literal (`[4, 5, 6]` to `[4, 5, 6, 7]`), 2 asked | **80%** | below 80% means the context hash is too fine |

Every query of a build goes to one Z3 process, each between `(push)` and `(pop)` (#247), so a build pays Z3's startup (`docs/COMPILER.md` §6) once rather than once per query; doc 95 §10.12 records the measurement.

### Automatic obligations (#500)

Measured by hand on 2026-12-21, not by `voltaic-bench`, for `docs/134 - The Invisible Solver.md` §5: `voltaic sig --deny panic crates/voltaic-lexer/vlt` with automatic panic obligations on. The figure is wall time for the whole process, release build, median of 7 runs, on a 32-core machine that two other builds were using. Reported, not asserted.

| Run | Time | Queries |
|---|---:|---|
| `sig --deny io` (parse and analyse 9 files, no solver) | 24 ms | 0 |
| `sig --deny panic`, empty cache | 45 ms | 29 asked, 38 repeats remembered within the run |
| `sig --deny panic`, warm cache | 27 ms | 0 asked, 67 remembered |
| cold solve / analysis | **0.9×** | 10× is a design failure |
| warm solve / analysis | **0.1×** | |

79 obligations were generated and none was proved without a change, so the time passed and the test still said remove. §6 of that document records what became of the engine.

## Watch latency

**Not measured, and the reason is worth more than a number would be.**

Plan 09's watcher rebuilds on a filesystem event, so its latency is `notify`'s delivery plus a transpile plus a write. The transpile is the column above — tens of microseconds — and the other two are the filesystem's, which is not Voltaic's claim to make.

Measuring the whole thing would produce a number dominated by `notify`'s debounce and the page cache, reported as though it described the compiler. That is the failure mode plan 44 §1.4's *losses reported* discipline exists to prevent, so this section reports the loss instead: **the row did not measure what its register cell asked for**, because the measurement would have been misleading. The successor is whoever wants an end-to-end figure and is willing to name the filesystem in it.

## Eval and REPL latency

Industrial/voltaic#40: `voltaic eval` and `voltaic repl` compile every input through stable rustc at `-C opt-level=0` with incremental on, in a session directory that lasts as long as the session (doc 86 §8.10). The figure is wall time for one `voltaic eval`, start to exit, measured 2026-12-14 on a 32-core machine under a load average of 26 to 37 (other builds were running). rustc 1.97.1, a debug build of `voltaic`. *Cold* is the first input in a fresh session directory; *warm* is a later input in the same directory (`--session`), which is what every `repl` input after the first is.

| Mode | Cold, median | Warm, median | Samples |
|---|---:|---:|---|
| Outside a project (bare rustc) | 554 ms | 535 ms | 5 cold, 10 warm |
| Inside a Cargo project (`tests/repl_project/`, two crates) | 764 ms | 730 ms | 3 cold, 6 warm |

**Warm is barely faster than cold, and that is the finding.** The session crate is a few dozen lines, so rustc's incremental cache has little to reuse: the time goes to linking against `std` and starting the process, not to compiling the input. `-C strip=debuginfo` was the one flag that moved it, from about 3 s to 1.6 s for a link under the same load, because the linker no longer copies `std`'s debug info. Inside a project, cargo adds its own startup and a freshness check of the dependencies, which the persistent target directory keeps from rebuilding them. No nightly flag and no Cranelift backend was tried; the ruling excludes both.

## Check loop latency

Industrial/voltaic#39 slice 2: `voltaic check --watch` runs Lattice at once on every save and rustc (`--emit=metadata`, one file) 300 ms after the last one (doc 109 §5). Each figure is what the loop prints itself: milliseconds from the moment it took the save to the end of that pass, so it includes the debounce and excludes `notify`'s delivery, for the reason *Watch latency* above gives. Measured 2026-12-18 on a 32-core machine under a load average of 10 to 15, rustc 1.97.1, a debug build of `voltaic`, one trailing newline appended per save, eight saves after the first pass. Reported here and asserted nowhere.

| File | Lines | Lattice, provisional | rustc's verdict | First Lattice pass |
|---|---:|---:|---:|---:|
| `examples/control.vlt.md`, the largest example | 351 | 23–24 ms | 334–358 ms (clean) | 63 ms |
| `crates/voltaic-parser/vlt/parser.vlt.md`, the compiler's largest file | 1,135 | 232–238 ms | 434–484 ms | 235 ms |

**The debounce is most of the verdict for a small file**: rustc's metadata pass on `control.vlt` takes about 45 ms once started, and the other 300 are the wait for a second save. On `parser.vlt` Lattice is slower than the debounce, so rustc starts when Lattice ends, not 300 ms after the save, and its pass takes about 200 ms. `parser.vlt` is one module of a crate, so rustc's verdict there is a failure on its `crate::` imports; the time is still the time a lone-file check takes. A crate-wide `cargo check` was not measured, because the loop does not run one (doc 109 §5.4).

## Edit loop

Industrial/voltaic#538: `voltaic check` skips rustc when nothing rustc reads has changed since its last clean run on the file (doc 143 §5). The key covers the emitted Rust's token stream, the compiler, `rustc --version --verbose`, the arguments and the build flags in the environment. Each figure is the **median of 10** wall-clock `voltaic check` runs, start to exit. *Before* is `--no-skip`, which is what every check did until now; *after* is the default. *No edit* runs the same file again; *layout edit* appends a newline before each run, which changes the source and its hashes but not the Rust's tokens. Measured 2026-12-28 on a 32-core machine under a load average of 28 to 43 (other builds were running), with a debug build of `voltaic`, by `.tmp/bench_skip.sh`, which is not committed. Reported here and asserted nowhere. `crates/voltaic-cli/tests/skip.rs` asserts the behaviour through the reporter (`--explain-skip`), not through time.

| File | Edit | Before | After |
|---|---|---:|---:|
| `examples/control.vlt.md` | no edit | 291 ms | 376 ms |
| `examples/control.vlt.md` | layout edit | 437 ms | 313 ms |
| `crates/voltaic-parser/vlt/parser.vlt.md` | no edit | 1,831 ms | 2,130 ms |
| `crates/voltaic-parser/vlt/parser.vlt.md` | layout edit | 1,672 ms | 1,678 ms |

**On a lone file the skip saves less than the noise, and that is the finding.** A single-file check runs rustc with `--emit=metadata`, which *Check loop latency* above measured at about 45 ms once started. The rest of a check is Voltaic's own front end and Lattice, and a hit still runs those, because the key is computed from the emitted Rust. Under this load the run-to-run spread is larger than 45 ms, so the rows above go both ways. `parser.vlt.md` never hits: its lone-file rustc verdict fails on its `crate::` imports, and only a clean run is recorded. The first version of the key hashed the `voltaic` binary's bytes, as `Fingerprint.current` does. A debug binary is 131 MB, and hashing it made every hit about 100 ms *slower* than running rustc. The key now names the binary by its path, size and modification time instead, as cargo names a compiler. The saving the skip was built for is the warm `cargo check` that `check --watch` runs inside a Cargo project (doc 109 §5.4), which costs seconds rather than tens of milliseconds. That pass was not measured here.
