# 123 — Plan 125: Verifier export

Industrial/voltaic#58. Doc 89 row 125. Written 2026-12-20.

`voltaic build --kani` writes the refinements of every `pub` function as a
[Kani](https://model-checking.github.io/kani/) function contract, and a harness that checks
it. Lattice and Z3 prove a refinement at every **call**; Kani checks the **body** against
it, in the Rust the emitter produced. So the export checks the emitter as well as the
program, which neither the solver nor `voltaic lean` (which models the source) can do.

## 1. Rulings this plan implements

The owner accepted every recommendation of the 2026-12-06 triage and its 2026-12-12
update on #58.

| Q | Ruling | Where |
|---|---|---|
| 1 | An opt-in output mode, every addition behind `#[cfg_attr(kani, …)]`, so a normal build names nothing outside `core`/`alloc`/`std` | §2 |
| 2 | The verifier is Kani. Its contracts are unstable and need `-Z function-contracts` (rechecked 2026-12-18 against the `kani::contracts` docs) | §5 |
| 3 | `requires` from a `pub` function's refined parameters; `ensures` from its `where result`, since #155 shipped postconditions | §2 |
| 4 | A nightly job over `tests/refine/` that gates nothing, with a 10-minute budget | §5 |
| 5 | One predicate printer, shared with the run-time checks | §4 |

## 2. What the flag writes

For `tests/refine/exported.vlt`:

```
pub clamp : u64 -> u64 -> u64 where result <= limit
clamp limit (x where x < 1000) =
  | x <= limit = x
  | _          = limit
```

the output (`crates/voltaic-cli/tests/kani/exported.vrs`) is the ordinary function with two
attributes added, and one module at the end of the file:

```rust
#[cfg_attr(kani, kani::requires(x < 1000))]
#[cfg_attr(kani, kani::ensures(|__vlt_result| (*__vlt_result) <= limit))]
pub fn clamp(limit: u64, x: u64) -> u64 { … }

#[cfg(kani)]
mod __vlt_kani {
    #[kani::proof_for_contract(super::clamp)]
    fn clamp() {
        let _ = super::clamp(kani::any(), kani::any());
    }
}
```

- **Which functions.** A top-level `pub` function with a refined parameter or a `where
  result`. A private function is left alone: its contract is an internal matter that the
  solver already discharges at every call, and an exported contract is a promise to
  callers outside the crate.
- **`requires`**, one per refined parameter, in clause order.
- **`ensures`**, from `where result`. Kani hands the closure a reference to the result, so
  `result` is printed as `(*__vlt_result)`. That spelling also works for `result.len`,
  which becomes `(*__vlt_result).len()` and auto-references.
- **The harness** passes `kani::any()` for every parameter and lets rustc infer each type
  from the call. Kani assumes the `requires` before the call and asserts the `ensures`
  after it.
- **Nothing else changes.** A program with no such function is byte-identical with and
  without the flag, and `refine.rs`'s identity, which builds without it, is untouched.
  Plain rustc compiles the output and never sees an addition, because `kani` is a cfg only
  the verifier sets. A crate that builds the output under Cargo's `check-cfg` should declare
  it (`[lints.rust] unexpected_cfgs = { check-cfg = ["cfg(kani)"] }`), as
  `scripts/kani-nightly.sh` does.

The pass is `crates/voltaic-driver/vlt/kani.vlt`, run by `build` after analysis, so only a
program whose refinements the solver accepted is exported. `check` refuses the flag, as it
does `--verifiable`.

## 3. What the export refuses

Both are refusals of the **export**, not of the program: the same file builds without the
flag. Cases are under `crates/voltaic-cli/tests/kani/`, with their `.stderr`, and
`code_coverage.rs` reads that corpus.

| Code | When | Why |
|---|---|---|
| `VLT0811` | a parameter whose written type is not an integer, `bool` or `char`, or a generic function | the harness needs a `kani::any()` value for every parameter. A slice needs `kani::vec::any_vec` or a bounded array, and choosing the bound is a design question this milestone leaves open (§7) |
| `VLT0812` | a method, a function of more than one clause, or a parameter written as a pattern | a Kani contract is one per function and names the parameters. A clause's refinement is about that clause's bindings, and the emitter names a multi-clause function's parameters itself |

## 4. One printer

A refinement is spelled in Rust in one place: `assertion::runtime` in
`crates/voltaic-driver/vlt/assertion.vlt`, which `@checked` (#155) already used for its
`assert!`s. It reads `.len` as `.len()` and maps `result` to the result's Rust name. The
plan split it into `runtime_with`, taking that name as an expression, so `@checked` passes
the `let`-bound `__vlt_result` and the export passes `(*__vlt_result)`. The text is then
printed by the emitter's own `emit_expr`, made public for this, so a predicate has one Rust
spelling whichever way it reaches the output. `contract.vlt`'s checked types (#52, #156)
print nothing: the check there is the author's own function, so there is no second printer
to share with.

## 5. The nightly job

`.github/workflows/kani-nightly.yml`, on a schedule and by hand. It bootstraps, builds
`voltaic`, installs Kani with `cargo install --locked kani-verifier && cargo kani setup`, and
runs `scripts/kani-nightly.sh`: every `tests/refine/*.vlt` is built with `--kani`; each that
exports something becomes a scratch crate run under `cargo kani -Z function-contracts`. The
Kani step has the ruled 10-minute budget. The workflow is not in `ci.yml`'s `CI Pass` and
must not become a required check: a red run is a finding to triage.

Not measured yet: Kani is not installable from this repository's devenv (it is not in
nixpkgs), so the first scheduled run is the first measurement. Record it here.

## 6. Gates

- `crates/voltaic-cli/tests/kani.rs`: every `tests/refine/` program builds under `--kani`;
  one that exports nothing is byte-identical to the default; one that exports matches its
  golden under `crates/voltaic-cli/tests/kani/`, still compiles and prints its `.stdout`
  under plain rustc, and names Kani only inside its cfg; every refusal matches its
  `.stderr`, and the same file builds without the flag.
- `build_command.vlt`'s test "the Kani export is opt-in".
- `refine.rs`, unchanged, keeps the default output's erasure identity.

## 7. What is left on #58

- **Slices and other non-scalar parameters** (`VLT0811`): a harness would need
  `kani::vec::any_vec::<T, N>()` or a bounded array, which needs a bound chosen per
  function. A follow-up should rule on where that bound is written.
- **Methods and multi-clause functions** (`VLT0812`).
- **The first measured run**, against §5's budget.
- **Contract stubbing** (`#[kani::stub_verified]`), so a caller's harness uses a callee's
  checked contract instead of its body. Nothing emits a caller harness today.
