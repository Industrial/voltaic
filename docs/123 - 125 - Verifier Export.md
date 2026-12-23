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

For `tests/refine/exported.vlt.md`:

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
- **The harness** passes an arbitrary value for every parameter and lets rustc infer each
  type from the call. Kani assumes the `requires` before the call and asserts the
  `ensures` after it. For a scalar the value is `kani::any()`; §2.1 has the rest.
- **Nothing else changes.** A program with no such function is byte-identical with and
  without the flag, and `refine.rs`'s identity, which builds without it, is untouched.
  Plain rustc compiles the output and never sees an addition, because `kani` is a cfg only
  the verifier sets. A crate that builds the output under Cargo's `check-cfg` should declare
  it (`[lints.rust] unexpected_cfgs = { check-cfg = ["cfg(kani)"] }`), as
  `scripts/kani-nightly.sh` does.

### 2.1 Parameters that are not scalars

Added 2026-12-21. `tests/refine/exported_shapes.vlt.md` and its golden,
`crates/voltaic-cli/tests/kani/exported_shapes.vrs`, hold a function for each row but the
`Option` one.

| Written type | Harness argument | Also written |
|---|---|---|
| an integer, `bool`, `char` | `kani::any()` | |
| a tuple, `Option` or `[T; N]` of admitted types | `kani::any()` | |
| a plain `data` of the file | `kani::any()` | `#[cfg_attr(kani, derive(kani::Arbitrary))]` on the type, and on every `data` its fields name |
| `&T`, `&mut T` of any row above | `&kani::any()`, `&mut kani::any()` | `#[cfg_attr(kani, kani::modifies(p))]` for `&mut` |
| `&[T]`, `&mut [T]` | `kani::slice::any_slice_of_array(&kani::any::<[_; B]>())`, or `…_mut(&mut …)` | `#[kani::unwind(B + 1)]` on the harness; `modifies` for `&mut` |
| `Vec<T>`, `&Vec<T>`, `&mut Vec<T>` | `kani::vec::any_vec::<_, B>()`, borrowed as written | `#[kani::unwind(B + 1)]` |

- **A plain `data`** has no generics, no refinement, no range, is not a union or a
  `@states` type, and every field is itself admitted. The derive is added only to a type
  an exported function takes, so a file that exports nothing about a type leaves it alone.
  Kani's derive is the one thing the export writes outside a function, and it is behind
  the same cfg.
- **The bound `B`** answers the question §7 used to leave open: it is written on the
  command line, once per build. `--kani` uses 4, and `--kani-bound N` (which implies
  `--kani`) uses `N`. A slice argument is every sub-slice of an arbitrary `[T; B]`, so it
  covers every length from 0 to `B`; `any_vec` covers the same lengths. A per-function
  bound would need a place in the source to write it, which is surface, and the ruling
  admitted an output mode only.
- **`kani::unwind(B + 1)`** is written on a harness with a bounded argument, so a loop over
  it is unwound far enough for every admitted length and Kani reports a loop that needs
  more instead of running without limit.
- **`kani::modifies`** names each `&mut` parameter. Without it Kani's contract check
  refuses the first write through the reference (`Check that *var is assignable`), which
  the first measured run found (§8).
- **Still refused, `VLT0811`:** `&str` and `String` (the export has no bounded arbitrary
  text to write), `Box`, maps and sets, a reference with a written lifetime, a generic or
  refined `data`, and a type from another file or crate, whose derive this file cannot
  write.

The pass is `crates/voltaic-driver/vlt/kani.vlt.md`, run by `build` after analysis, so only a
program whose refinements the solver accepted is exported. `check` refuses the flag, as it
does `--verifiable`.

## 3. What the export refuses

Both are refusals of the **export**, not of the program: the same file builds without the
flag. Cases are under `crates/voltaic-cli/tests/kani/`, with their `.stderr`, and
`code_coverage.rs` reads that corpus.

| Code | When | Why |
|---|---|---|
| `VLT0811` | a parameter whose written type is outside §2.1's table, or a generic function | the harness needs an arbitrary value for every parameter, and §2.1 lists the types it can write one for |
| `VLT0812` | a method, a function of more than one clause, or a parameter written as a pattern | a Kani contract is one per function and names the parameters. A clause's refinement is about that clause's bindings, and the emitter names a multi-clause function's parameters itself |

## 4. One printer

A refinement is spelled in Rust in one place: `assertion::runtime` in
`crates/voltaic-driver/vlt/assertion.vlt.md`, which `@checked` (#155) already used for its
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

The script also builds every `crates/voltaic-cli/tests/kani/refuted/*.vlt` with
`--no-refine --kani` and requires Kani to **refute** it: a false refinement that verifies
fails the job. §8 is the first measured run.

## 6. Gates

- `crates/voltaic-cli/tests/kani.rs`: every `tests/refine/` program builds under `--kani`;
  one that exports nothing is byte-identical to the default; one that exports matches its
  golden under `crates/voltaic-cli/tests/kani/`, still compiles and prints its `.stdout`
  under plain rustc, and names Kani only inside its cfg; every refusal matches its
  `.stderr`, and the same file builds without the flag.
- `kani.rs` also pins `--kani-bound 9` as a change of the bound and nothing else, and
  `tests/kani/refuted/false_promise.vlt`: refused by the solver with `VLT0803`, and with
  `--no-refine --kani` exported as its golden.
- `kani.vlt`'s unit test of the argument written for each type of §2.1.
- `build_command.vlt`'s tests "the Kani export is opt-in" and "a Kani bound turns the
  export on and must be a length".
- `refine.rs`, unchanged, keeps the default output's erasure identity.

## 7. What is left on #58

Nothing that the export itself can do today. What remains is owned elsewhere:

- **Methods.** A refinement on a method never reaches the export. Analysis refuses it
  first, with `VLT0801` *"a refinement may only refine a parameter of a top-level
  function"* (doc 95's fragment), for a member of a `data` and for an `Owner::name`
  function alike; measured 2026-12-21. So there is no refined method to export, and
  `VLT0812`'s method arm is a guard that nothing reaches today. When doc 95 admits a
  method's refinement, the export needs a receiver, and §2.1 already writes one for a
  plain `data` (`kani::any()` after the derive). That belongs to the plan that widens the
  fragment.
- **Functions of more than one clause, and pattern parameters** (`VLT0812`). A contract
  names the function's parameters and a clause's refinement names that clause's bindings.
  The refusal says to write one clause with a guard ladder, which is always possible.
- **Contract stubbing** (`#[kani::stub_verified]`). Nothing emits a caller harness.
- **Text.** `&str` and `String` parameters (§2.1).

## 8. The first measured run

2026-12-21, on the development machine, in a `rust:1-bookworm` container, because Kani is
not in nixpkgs: `cargo install --locked kani-verifier && cargo kani setup` gave **Kani
0.68.0 with CBMC 6.11.0**. Each golden below was copied in as `src/main.rs` of a scratch
crate with `scripts/kani-nightly.sh`'s manifest and run with
`cargo kani -Z function-contracts`. The goldens are the committed text, so this is a run
of exactly what `kani.rs` pins.

| Golden | Harnesses | Result | Wall time |
|---|---|---|---|
| `tests/kani/exported.vrs` | `clamp`, `remaining` | 2 verified, 0 failed | 1 s |
| `tests/kani/exported_shapes.vrs` | `first`, `total`, `bump`, `zero`, `count`, `pair`, `fixed` | 7 verified, 0 failed | 7 s |
| `tests/kani/refuted/false_promise.vrs` | `clamp` | **refuted**: `Failed Checks: \|__vlt_result\| (*__vlt_result) < limit` | 1 s |

That is #58's two verifier criteria: a fixture's refinement is proved over the generated
Rust, and a deliberately false one is rejected. Nine seconds for all three is far inside
the ruled 10-minute budget. The times are of a warm container, and exclude Kani's install
and its first build of its own library, which the workflow's install step pays.

Two things the run found:

- `bump`, the first `&mut` parameter, failed with `Check that *var_5 is assignable`.
  Kani's contracts need a `modifies` clause for a write through a reference, so the
  export now writes one (§2.1).
- An earlier draft of the fixture took an `Option<u32>`, and Kani verified it. It was
  dropped only because `refine.rs` forbids `Option<` anywhere in an erased program;
  `kani.vlt`'s unit test covers the argument instead.

What this run is not: the scheduled workflow has not run on GitHub yet, and
`scripts/kani-nightly.sh` itself was not executed end to end here, because the container
holds Kani and the devenv holds `voltaic`. Its steps were run by hand as above.
