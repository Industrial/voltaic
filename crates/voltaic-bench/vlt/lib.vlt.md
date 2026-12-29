# The benchmark library

The benchmarks make two kinds of statement. The zero-cost claim is an equality: a
Voltaic function and the Rust a person would write by hand compile to the same
optimised code. Speed is a report: how long transpiling takes, and what the refinement
stage adds. This crate holds the measuring for both, and
`crates/voltaic-bench/tests/zero_cost.rs` and the binary in [`main`](main.vlt.md) are
its two callers.

- [`pair`](pair.vlt.md) finds the Voltaic and Rust files to compare;
- [`ir`](ir.vlt.md) compiles a Rust source and returns one function's LLVM IR or
  assembly with the names that differ by accident made equal;
- [`throughput`](throughput.vlt.md) times the transpile of one source;
- [`refinement`](refinement.vlt.md) times the solver over a corpus, cold and warm.

Why the claim is an equality of IR and not a timing is
[doc 38 §1.2](<../../../docs/38 - 44 - Zero-cost Benchmarks.md#12-within-noise-is-the-wrong-assertion-and-the-register-should-say-so>).

```voltaic
@!voltaic::propagate

module ir
module pair
module refinement
module throughput

pub import ir.{function_asm, function_ir, module_ir}
pub import pair.{Pair, pairs}
pub import refinement.{EDIT_FROM, EDIT_TO, Refinements, hit_rate, refinements}
pub import throughput.{throughput, transpile}
pub import voltaic_driver.rustc_path
```
