# Status

**Generated.** Every number here is measured from the working tree by
`crates/voltaic-cli/tests/status.rs` and compared in the gate, so a drifted
number fails the build. Rewrite it with:

```bash
VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test status
```

which rewrites and then **fails**, so the diff is reviewed rather than
absorbed into a green build.

Plan 47 (`docs/41 - 47 - Status and Declines.md`) built it. The posture is
doc 02's, taken from Emerald: *none of this is rounded up*.

---

## Plans

| Status | Rows |
|---|---:|
| `done` | 87 |
| `superseded` | 4 |
| outstanding | 0 |
| **total** | **91** |

`docs/04 - Voltaic Plan of Plans.md` is the register and the authority. **`done` is a register status, not a guarantee**: several rows record a later plan finding something they got wrong, which is why the register carries the correction and this table only counts.

---

## Source

| Crate | `src` | `tests` |
|---|---:|---:|
| `voltaic-ast` | 3000 | 0 |
| `voltaic-bench` | 754 | 576 |
| `voltaic-cli` | 12777 | 32641 |
| `voltaic-dap` | 1225 | 308 |
| `voltaic-diag` | 1538 | 176 |
| `voltaic-driver` | 48826 | 3056 |
| `voltaic-emit` | 6481 | 4847 |
| `voltaic-fmt` | 4556 | 3076 |
| `voltaic-fuzz` | 107 | 468 |
| `voltaic-lattice` | 21466 | 5543 |
| `voltaic-lexer` | 3426 | 1444 |
| `voltaic-lift` | 3361 | 515 |
| `voltaic-lsp` | 4812 | 3623 |
| `voltaic-mcp` | 650 | 1337 |
| `voltaic-parser` | 13711 | 1252 |
| `voltaic-seed` | 178 | 1439 |
| `voltaic-ts` | 982 | 313 |
| **total** | **127850** | **60614** |

---

## Generations

| Generation | Crates | Seed |
|---|---:|---|
| `g2` | 8 | `seed/voltaic-g2.wasm` |
| `g4` | 9 | `seed/voltaic-g4.wasm` |

`seed/GENERATION` is the only copy of which crate is written in which generation, and `seed/` is the only place this repository tracks a binary. A crate's generation **is** a dispatch from doc 142 §5.2 (T1): `bootstrap.sh` runs `seed/voltaic-g2.wasm` for a crate marked `g2` and `seed/voltaic-g4.wasm` for one marked `g4`. Before T1 there was one blob and the column picked nothing, which doc 100 §10.8 records. There was never a `g3`.

A generation with no seed has been **retired**, which row 102 §3.1 permits only once no crate names it and `fixpoint` is green on its successor from two clean clones. `g1` is in that state; its name survives because `SEED.md`'s chain of `previous blob` links ends at the g2 blob g1 built, and that is how this blob came to be rather than where a file is. A g2 blob refreshed from the g2 tree is legal when the previous blob builds the tree that builds it and `fixpoint` is green on a clean clone (owner decision 2026-12-07, Industrial/voltaic#32 Q1 and #36 Q1).

---

## Corpora

| Corpus | Files | What it asserts |
|---|---:|---|
| `examples/*.vlt`, `*.vlt.md` | 101 | the CI-checked source of truth for what works |
| `tests/golden/*.vrs` | 100 | the generated Rust, as exact text |
| `crates/voltaic-cli/tests/ui/*.vlt`, `*.vlt.md` | 283 | the diagnostic a bad program gets |
| `crates/voltaic-cli/tests/lint/*.vlt` | 20 | the warning a questionable program gets |
| `crates/voltaic-cli/tests/run/*.stdout` | 206 | what a program prints |
| `crates/voltaic-cli/tests/explain/*.why` | 9 | the constraint chain behind an inference |
| `crates/voltaic-cli/tests/sidecar/*.sig` | 9 | the published signature, as exact text |
| `tests/unreachable/*.vlt` | 7 | the gaps below, asserted to **still fail** |
| `benchmarks/pairs/*.vlt` | 25 | generated and hand-written Rust, as identical IR |

**101 examples and 100 goldens is not an error.** `examples/lexical.vlt` deliberately does not parse — it is the error-path example, and `benchmarks/REPORT.md` excludes it from the throughput sweep for the same reason. Reporting "101 examples, all green" would be rounding up by exactly one file.

---

## Gaps

7 Rust constructs a Voltaic program cannot express. Read out of `docs/GRAMMAR.md`'s `UNREACHABLE` rows rather than listed again here, so the two cannot disagree; each has a fixture that the gate asserts **still fails**, so closing a gap breaks the build until both documents are updated.

| Construct | Fixture |
|---|---|
| Broadcasting `.+ .- .* ./` | `tests/unreachable/broadcast.vlt.md` |
| Functional update through a path | `tests/unreachable/over.vlt.md` |
| Macro definitions | `tests/unreachable/macro_def.vlt.md` |
| Operator declaration | `tests/unreachable/operator.vlt.md` |
| Pattern synonyms | `tests/unreachable/synonym.vlt.md` |
| Qualified paths `<T as Trait>::f` | `tests/unreachable/qualified_path.vlt.md` |
| deriving templates | `tests/unreachable/template.vlt.md` |

Full grading, with the nearest working alternative for each: `docs/GRAMMAR.md`. Deliberate refusals are a different thing and live in `docs/DECLINED.md`.

---

## Corrections to frozen documents

Docs 01–85 are generation 1's record and are not edited (doc 04 rule 3, row 104 leaf 7). Where one states something the tree now contradicts, the correction is dated here instead, and its evidence is measured like every number above.

| Document | Corrected | What the tree says instead |
|---|---|---|
| `docs/35 - 40 - LSP.md` | 2026-12-07, Industrial/voltaic#36 Q3 | §6 (out of scope, and decision 4) and §10.7 say the server answers no completion, hover or go-to-definition, and name `capabilities_are_exactly_the_four_implemented`. `crates/voltaic-lsp/vlt/capabilities.vlt.md` advertises 13 providers beside text sync: `code_action`, `code_lens`, `completion`, `definition`, `document_formatting`, `document_symbol`, `execute_command`, `folding_range`, `hover`, `inlay_hint`, `references`, `rename`, `semantic_tokens`, and `crates/voltaic-lsp/tests/session.rs` asserts the set |

---

## What this document does not say

- **No coverage percentage.** `moon run :coverage` produces one. A number here would become a target, and it would mostly measure the emitter's match arms.
- **No test count as a quality measure.** The corpora above are counted because they are corpora; a total would invite reading it as a score.
- **No roadmap and no dates.** What is left is the register's outstanding rows. When they land is not a measurement.
- **No benchmark numbers.** `benchmarks/REPORT.md` has them, and plan 44 §1.2 deliberately keeps them out of the gate because they are timings. Copying one here would make this comparison flake.
- **No terseness ratio.** Doc 86 §1.1 and doc 97 §1.2 measure it, in documents that say what was measured and what was equalised. A bare `2.24×` in a status table would be quoted without the caveat that 1.76× is the grammar-only figure, and that the character saving over the whole compiler is **1.002×** — which doc 90 §1 is about. The project's own §1.2 calls claiming the library's share *rounding up*.
