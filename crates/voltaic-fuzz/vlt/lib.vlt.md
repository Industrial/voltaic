# The fuzz targets

This crate holds the bodies of the fuzz targets as ordinary functions, so the
deterministic sweep in `crates/voltaic-fuzz/tests/` and the `cargo fuzz` harnesses call
the same code. Everything is in [`target`](target.vlt.md) and re-exported here. Why the
logic is split from the harnesses is
[doc 37 §1.2](<../../../docs/37 - 42 - Fuzzing.md#12-the-split-is-load-bearing-not-stylistic>).

```voltaic
@!voltaic::propagate

module target

pub import target.{FUZZ_TIMEOUT_MS, emit_program, lex_source, parse_program, refine_program, roundtrip, solve_program}
```
