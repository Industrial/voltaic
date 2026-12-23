# 128 — Plan 130: TypeScript declarations

Industrial/voltaic#56. Doc 89 row 130. Written 2026-12-20.

`voltaic ts <file>` prints TypeScript types and guards for the `data`, `type` and `const`
declarations of a `.vlt` file, for the JSON serde's default encoding writes. The types and
guards can then be shared with a browser client. `tsc --strict` checks the output.
`docs/TYPESCRIPT.md` is the user-facing account and the charter note. This document
records the rulings it implements, the decisions made along the way, and what is left.

## 1. Rulings this plan implements

The owner accepted every recommendation of the 2026-12-12 triage update on #56.

| # | Ruling | Where |
|---|---|---|
| 1 | Admitted as `voltaic lean` was: a printer beside `build`, `tsc --strict` its checker | `docs/TYPESCRIPT.md`, "The charter note" |
| 2 | `data`, `type` and `const` only, listed and skipped; a ranged `data` prints as `number` plus a guard | §3 |
| 3 | Types and schemas only; no function bodies | §3 |
| 4 | serde's default, externally tagged JSON; the round trip is tested inside a test crate only | §4, §6 |
| 5 | `crates/voltaic-ts`, written in `.vlt`, in `seed/GENERATION` and every crate list; `tsc` in `devenv.nix` and CI | §5 |
| 6 | Start once #289 settled the surface; it is closed | — |

## 2. Shape of the crate

`crates/voltaic-ts/vlt/` holds five files, each one concern:

- `printer.vlt`: `print`, the candidate list, and the fixpoint described below;
- `declaration.vlt`: one `data`, `type` or `const` to text;
- `shape.vlt`: one type to a `Shape`, a TypeScript type with its guard expression;
- `value.vlt`: a `const`'s literal value;
- `lib.vlt`: the module list and re-exports.

`prelude/guards.ts` is the guard prelude, copied verbatim into every output
(`include_str!`). Its names carry `__vlt_` and are not exported, so two printed files never
collide and a user name never shadows one.

**A greatest fixpoint, not lean's least one.** `voltaic lean` admits a declaration once
everything it names has been admitted, so mutually recursive types are never modelled.
TypeScript type aliases and function declarations are order-independent and may be
recursive, so `print` starts by assuming every `data` and `type` prints, then removes any
that fails against that set, and repeats until nothing more is removed. A recursive
`data Tree = Leaf | Node (Box Tree) (Box Tree)` prints, and a type that names a skipped
type is skipped with it (`Holder` in `tests/golden/declined.vlt`).

## 3. The fragment

As ruled: `data`, `type` and `const`. Every other item kind is listed with a reason, and the
file is still printed. Within those three, the declined cases and their reasons are
`docs/TYPESCRIPT.md`'s table. Two of them are decisions this plan made and the ruling did
not state:

- **Generic `data` and aliases were declined in milestone 1, and print since §7.**
- **`const` prints only literals.** A computed value (`2 * 3`) would need an expression
  printer, which is the start of function bodies. Ruling 3 excludes those.

The ranged `data` is ruling 2's case: `data Percent = 0..=100` prints as
`export type Percent = number` with `isPercent` checking a safe integer in `[0, 100]`.

## 4. The encoding, and one decision about integers

One encoding, serde's default (ruling 4). Every integer type is `number`. Its guard
requires `Number.isSafeInteger` within the type's bounds, clamped to ±(2⁵³ − 1). The choice
was between three options:

- printing `u64` as `number` and accepting what `JSON.parse` returns, which silently
  changes values above 2⁵³;
- printing it as `bigint`, which `JSON.parse` never produces, so no serde output would match;
- **checking safety in the guard.** A guard that accepts a value means the value is the one
  serde wrote, and an unrepresentable one is rejected rather than rounded.

The third is the only one under which "the guard accepts it" means "it decoded correctly".

## 5. Where it is wired

- `Cargo.toml` (member and workspace dependency), `seed/GENERATION` (`voltaic-ts 130 g2`,
  after `voltaic-lean`), `.gitignore` (`crates/voltaic-ts/src/`).
- `crates/voltaic-ts/moon.yml` with its `dependency_sources`; `crates/voltaic-cli/moon.yml`
  gains voltaic-ts's. `moon_project_graph.rs`, `directory_structure.rs` and `port.rs` read
  these and pass; `no_comments.rs` lists the crate.
- `voltaic ts` in `crates/voltaic-cli/vlt/ts_command.vlt.md`, the seventeenth command
  (`run.vlt`'s count test and `cli_surface.rs`'s `SURFACE`).
- `scripts/ts-check.sh`, `moon run :ts-check`, the push gate (`devenv.nix`
  `prePushTargets`), `pkgs.typescript` in `devenv.nix`, and CI's `ts` job, which builds
  `typescript` and `nodejs-slim` from `devenv.lock`'s nixpkgs as the `lean` job builds Lean.

No diagnostic code was needed. A skipped declaration is a listed outcome, as in `lean`, and
not a diagnostic, because nothing is wrong with the program. VLT0194–VLT0196 were reserved
for this plan and are left unused.

## 6. What milestone 1 left

Milestone 1 (`d4dfb4bb`) left three things: the Rust half of the round trip (AC 2),
generic declarations, and the book page. §7 to §9 are those three, written 2026-12-21.

## 7. Generic declarations

A generic `data` or `type` prints as a generic TypeScript type, and its guard takes one
guard per type parameter after `value`:

```ts
export function isPage<A, B>(value: unknown, __vlt_A: (value: unknown) => boolean, __vlt_B: (value: unknown) => boolean): value is Page<A, B>
```

- **`Scope` replaces the list of known names** in `shape.vlt`. It holds each printable
  type with its arity, and the parameters of the declaration being printed. An atom that
  is a parameter has the shape `A` with the guard `__vlt_A`. A use `Page<u8, String>` has
  the type `Page<number, string>` and the guard
  `((value: unknown) => isPage(value, __vlt_int(0, 255), __vlt_string))`.
- **Parameters are spelled in upper case,** as the parser's `rust_generic` spells them in
  the emitted Rust. A `data`'s field types already carry that spelling when the printer
  sees them. An alias's do not (`TypeAlias.generics` is the source text `a b`), so the
  alias's parameters are matched in lower case and printed in upper case.
- **The fixpoint is unchanged.** A recursive `List a` names itself with one argument, and
  its arity is in the scope from the first round.
- **Four cases stay declined**, each with its reason (`tests/golden/declined.vlt`): a
  lifetime parameter, a phantom parameter (the emitted struct has a `PhantomData` field
  that serde writes), a field over a type constructor (`f String`, doc 115), and a generic
  type used with the wrong number of arguments or with none. The last one is the printer
  declining what tsc would reject. It is not a type check of the program: rustc rejects the
  same use in the Rust.

`tests/golden/generics.vlt` is the fixture. No diagnostic code was needed.

## 8. The round trip (AC 2)

The ruling asked for a test that encodes with the generated Rust plus serde and decodes
with the guards, and the reverse, inside a test crate only. `docs/TYPESCRIPT.md`, "The
round trip", describes what was built. Three decisions were made here:

- **The test lives in `voltaic-ts`'s own tests, not in a new crate.** A crate under
  `crates/` is written in Voltaic and listed in `seed/GENERATION`, and a test that only
  holds values is neither. `serde` and `serde_json` are dev-dependencies of `voltaic-ts`,
  so nothing that ships names them.
- **The generated Rust is a committed golden, `contract.vrs`, included by the test.** A
  test cannot compile Rust that is generated while it runs without a nested cargo build,
  and a build script would make the published crate depend on the driver.
  `ts_command.rs` runs `voltaic build` on `contract.vlt` and fails if the committed file
  differs, so the included Rust is the emitter's output.
- **Two committed files carry the values, because the halves run in different CI jobs.**
  The gates job has cargo and no tsc. The `ts` job has tsc and node and does not
  bootstrap the compiler. Each side writes one file and reads the other, and fails when
  the file it writes has drifted.

The contract covers every row of the encoding table. It includes a `u64` at 2⁵³ − 1, a
`char` outside ASCII, a string with an escape, a ranged `data`, generic types, and a
recursive type.

One thing found while writing it, and not changed: a ranged `data` that derives
`Deserialize` is decoded by serde into its field directly, so the Rust accepts an
out-of-range integer that `Percent::new` would refuse. The guard rejects it.
`docs/TYPESCRIPT.md` states this. Making the derive go through `new` is a change to the
emitter for #156, not to this backend.

## 9. The book page

`www/src/reference/typescript.md`, listed in `SUMMARY.md` under Reference. Its samples
are `text` and `ts` blocks. They are not `{{#include}}`s, because `site.rs` requires an
include to come from `examples/`, and `examples/` is the corpus `voltaic build` runs,
which a contract that imports serde cannot join without a dependency.

## 10. State of #56

| AC | State |
|---|---|
| 1. An example module emits TypeScript that passes `tsc --strict` in CI | met: the `ts` job, four goldens |
| 2. A value encoded by the Rust output decodes with the TypeScript output, and the reverse | met: §8 |
| 3. A module outside the fragment is refused | replaced by ruling 2: listed and skipped |
| 4. The charter note | met: `docs/TYPESCRIPT.md` |
| 5. The compiler's source names no TypeScript library | met: the output imports nothing |

Recommended state: **close #56**. Not built, and each needs its own ruling under the
charter note: refined `data` (the guard needs an expression printer), `@serde`
attributes (a second encoding), and function bodies.
