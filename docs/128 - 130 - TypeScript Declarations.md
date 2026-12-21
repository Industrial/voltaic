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

- **Generic `data` and aliases are declined.** A guard for `Wrapper<A>` needs a guard for
  `A` as a parameter, `isWrapper(value, isA)`, which is a different calling convention from
  every other guard. It is the natural next step, and it does not change the encoding.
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
- `voltaic ts` in `crates/voltaic-cli/vlt/ts_command.vlt`, the seventeenth command
  (`run.vlt`'s count test and `cli_surface.rs`'s `SURFACE`).
- `scripts/ts-check.sh`, `moon run :ts-check`, the push gate (`devenv.nix`
  `prePushTargets`), `pkgs.typescript` in `devenv.nix`, and CI's `ts` job, which builds
  `typescript` and `nodejs-slim` from `devenv.lock`'s nixpkgs as the `lean` job builds Lean.

No diagnostic code was needed. A skipped declaration is a listed outcome, as in `lean`, and
not a diagnostic, because nothing is wrong with the program. VLT0194–VLT0196 were reserved
for this plan and are left unused.

## 6. What is left on #56

- **The Rust half of the round trip (AC 2).** `tests/decode/shapes.check.ts` runs every
  guard over JSON written to serde's rules by hand, both values serde writes and values it
  never would. That checks the TypeScript half. The ruling's test is a test crate that
  encodes values with the generated Rust plus `serde`/`serde_json` (as dev-dependencies of
  that crate only, so the emitted Rust still names no dependency), decodes them with the
  guards under node, and does the reverse. It needs the test to run `voltaic build` on the
  fixture and compile the result against serde. It is not built here.
- **Generic declarations** (§3).
- **A book page in `www/`** (the ticket's wave-3 leaf). `docs/TYPESCRIPT.md` is the
  reference until then.

Recommended state: **keep #56 open** for the round-trip test crate. AC 1 (an example
passes `tsc --strict` in CI), AC 4 (the charter note) and AC 5 (the compiler names no
TypeScript library) are met. AC 3 was replaced by ruling 2.
