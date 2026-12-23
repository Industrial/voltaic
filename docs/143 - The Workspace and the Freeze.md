# 143 — The Workspace and the Freeze

Status: `design`, batch 1 B of `docs/138 - Voltaic 4 Plan of Plans.md` (§3.2), awaiting
the owner at G0.
Programme: Industrial/voltaic#503. Tickets: #529, #531, #532, #534, #538 (each one's
wave 1).
Written 2026-12-23 against `v4/phase0` at `9bfb6bce` (3.1.0 plus docs 138–141).

**Numbering.** This document takes doc number **143**. 142 and 144 are left to the other
two batch 1 agents (the turn, and the measurements). Like docs 139–141 it has **no plan
number**: each ticket's implementing agent takes one when it starts, and may split its part
of this document out into it.

**The rulings this document applies, and does not reopen.** The owner accepted every §6
recommendation of doc 138 and every open-question recommendation of docs 139–141 on
2026-12-23 (#503, two comments). These are this batch's own:

| Q | Ruling | Where it lands here |
|---|---|---|
| Q22 | #532 freezes the syntax, what a program means, the diagnostic codes and the interface format's version policy; **not** the bytes of the generated Rust | §3.1 |
| Q23 | a test-only second edition exercises the dispatch | §3.4 |
| Q24 | editions are for user code; seed generations stay for the compiler's own source; the compiler's source is written in the newest edition only | §3.5 |
| Q25 | the interface file is tracked in git with a drift gate; the signature, hash and skeleton sidecars merge; the source map stays separate | §1.2, §9 OQ1 |
| Q29 | #531's CI job runs on this repository from the first 4.x minor release | §2.5 |

Rulings from other batches this one leans on: Q2 (cut a g4 blob), Q5 (the 4.0 migrator
reads 3.x only), Q15 (`const` inferred only for private items), doc 139 OQ9 (`@voltaic.macro`
on an import until #529's interface covers the crate), doc 141 §1.4 (paths inside the
compiler, sidecars and hashes stay in Rust's `::` spelling).

Where a design here meets a question no ruling answered, it is an **open question with a
recommendation** in §9, and the body says *"proposed, §9 OQn"*.

---

## 0. What exists, and ten facts the tickets do not state

Read: doc 138 in full; the five tickets (none has comments); doc 98 (the signature
sidecar) §1, §4 and §10; doc 112 *Content Hashes* in full and *Dependency Signatures* §5 and
§11.5; doc 120 (the skeleton) §1–§7; doc 15 (the incremental cache) §1 and §10; doc 109 §8
(rename); `docs/JSON_OUTPUT.md`; docs 139–141 where they mention interfaces, sidecars or
editions; and the code named below.

What exists today:

| Piece | Where | What it is |
|---|---|---|
| signature sidecar | `<file>.vlt.md.sig`, written by `voltaic fmt` and `sig --emit`; `crates/voltaic-lattice/vlt/sidecar.vlt.md` | one line per published judgement, plus members, class requirements, refinements, contracts, `@lazy`, `@export`, and template source. **269** tracked under `crates/*/vlt/`, **312** in the tree |
| `VLT0901` | `sig_command.vlt.md`, `fmt --check` | a sidecar that disagrees with its source |
| `sig --semver` | `sidecar.vlt.md` `compare` | four kinds (added, removed, widened, narrowed) and contract changes; the exit status is the verdict; fixtures in `crates/voltaic-cli/tests/semver/` |
| content hashes | `crates/voltaic-driver/vlt/hash.vlt.md`, `voltaic hash` | `vh1:` BLAKE3 per definition, normalised, Merkle over the crate; sidecar `<file>.vlt.hash` |
| skeleton | `<stem>.skel.json`, `voltaic explain` | per-function call structure, after specialisation; untracked |
| compile cache | `crates/voltaic-driver/vlt/cache.vlt.md` | `cache_key` = source text + upstream sidecars + `Fingerprint::current` (the compiler binary's BLAKE3); on the `gen`/build-script path only |
| dependency signatures | `target/voltaic/sigs/<crate>-<version>-61.vlt.sig` | rustdoc-imported, same line format, untracked cache (#45) |
| rename | `crates/voltaic-lsp/vlt/rename.vlt.md` | LSP rename with `VLT0713`–`VLT0716` refusals |

The facts that shape the design:

1. **The sidecar has no version.** Its first line is `# voltaic 2 signature sidecar —
   generated, do not edit` (`HEADER`), and `read_sidecar` skips every line starting with
   `#`, so the header is never checked. A newer file is read as far as its line shapes
   happen to match; nothing refuses it. #529's third criterion has nothing to build on.
2. **Unknown line kinds are skipped, and the seed depends on that.** Docs 98 §10.16 and
   §10.17 each added a kind *"additively"* because the g2 seed's reader, which runs during
   `./bootstrap.sh` and resolves against the tracked sidecars, skips a line it cannot read.
   That is why neither change needed a seed refresh. Any format change must keep it true, or
   bring a refresh.
3. **Published crates carry no sidecars.** Every crate's `include` is
   `["src/**/*.rs", "vlt/**/*.vlt", "vlt/**/*.vlt.md", "Cargo.toml"]` (or a list with the
   same entries): no `*.sig`. And `resolve.vlt.md` finds a dependency's sidecars only at
   `<root>/crates/<name>/vlt/`, where `<root>` must hold both `Cargo.toml` and a `crates`
   directory (`workspace_above`). So cross-crate resolution works inside a workspace laid
   out like this one, and nowhere else. #529 RESEARCH 4's answer today is *"it does not"*.
4. **One part of the sidecar is written in the surface.** Every line kind prints types in
   Rust's spelling (`Option<char>`, `&mut Self`, `voltaic_lattice::Predicate`), so a surface
   change does not touch it, except **templates**: `publish.vlt.md`'s `sidecar_text`
   appends each published template's **Voltaic source**, one `|`-prefixed line per source
   line, which the importing file re-parses. That is the only part of the file an edition
   can reach.
5. **Hashes are crate-local and the compiler tracks none.** `vh1` takes a name from outside
   the crate by its path text (doc 112 §3), so a dependency's body edit moves no hash here.
   Doc 112 §5 decided the compiler commits no `.vlt.hash`: *"a sidecar that every
   concurrent change to a crate would have to regenerate is cost with no reader"*. All 32
   tracked hash files are fixtures under `crates/voltaic-cli/tests/hash/`.
6. **The skeleton is 25.4 MB for the compiler** (doc 120 §7) and #50's Q5 ruled it *"an
   uncommitted build output … never folded into `.vlt.sig`"*. Q25's *"merge the …
   skeleton sidecars"* contradicts that ruling read literally (§9 OQ1).
7. **`voltaic build` never runs rustc, and `voltaic test` does not exist.**
   `crates/voltaic-cli/vlt/run.vlt.md`'s command list is `build`, `cargo-check`, `check`,
   `eval`, `dap`, `explain`, `fmt`, `gen`, `hash`, `lift`, `migrate`, `new`, `repl`, `sig`,
   `ts`, `watch`. rustc runs in `check` (`RustcPass` in `check.vlt.md`: rustc, or
   `cargo check` inside a Cargo project), `check --watch`, `cargo-check`, and under cargo
   after `gen`. #538's sharp ask names two commands that do not do what it assumes.
8. **A hash survives what rustc's lints do not.** `vh1` is invariant under renaming a local
   (doc 112 §2.4), and the generated Rust is not: rename `count` to `Count` and rustc warns
   `non_snake_case`, which `-D warnings` makes an error. A rustc skip keyed on definition
   hashes would report green for a build that is red. #538's *"a cache key the compiler
   will already have"* is the wrong key for rustc's verdict, though it is the right one for
   a test's result (§5.2).
9. **The LSP already refuses the rename a CLI could do.** `VLT0716`'s second row refuses a
   rename of a name *"published in the file's `.vlt.sig` and another `.vlt` of the
   workspace imports it"* because a server request cannot edit that file. A command can.
10. **`--semver` compares judgements and contracts, and nothing else.** Members,
    requirements and refinements are published and not compared (doc 98 §10.17: *"`--semver`
    does not yet compare these lines"*); variants and instances are not published at all.
    A removed field or a new variant, both breaking in Rust, pass today.

---

## 1. #529 — one interface file per source file

### 1.1 What it holds

The interface file is everything another file or crate needs from one source file, and
nothing it does not. A downstream build reads it and never the `.vlt.md`.

| Line kind | Example | Exists in 3.x? | Reader |
|---|---|---|---|
| header | `# voltaic interface 1.0 — generated, do not edit` | no (unversioned header) | every reader, first |
| edition | `edition 4.0` | no | template re-parse (§3.6) |
| judgement | `peek : Cursor -> Option<char> ! none @ it shared` | yes | Lattice, `semver`, `sig` |
| member | `Point.x field`, `Point.area method` | yes | resolution (field or method, doc 87 §2.2) |
| variant | `Shape.Circle variant 1` (constructor, arity) | **no, new** | `semver` (§2.1), doc 141's constructor resolution |
| instance | `instance Display Square` | **no, new** | `semver`; #530's foreign-type instances |
| requirement | `Shape.area requires &self -> f64` | yes | instance signing (doc 98 §10.16) |
| refinement | `Port refines it.0 >= 1 and it.0 <= 49151 by Port::parse` | yes | Lattice, `semver` |
| contract | `clamp ensures result <= n` | yes | Lattice, `semver` |
| `@lazy`, `@export` | `@lazy table` | yes | emitter |
| macro | `loud macro` | **no, new** | doc 139 §5's macro recognition, rule 3 |
| unit | reserved for #530 (cross-file units) | no | #530 defines it |
| template | `\|both : Functor f => …` and `names` records | yes | `publish::inject` |
| hash | `hash vh1:3f… peek` | **no, new** (was `.vlt.hash`) | `semver` (patch against none), `diff --semantic`, test reuse (§5.6) |

Effect rows, modes and refinements were listed separately by #529's sharp ask. They are
already in the judgement (`! row @ modes`) and the refinement line, so they need no kind of
their own. Units are #530's to define, and the format reserves the word so that #530's
addition is a minor version (§1.3).

**Hashes are published only for published definitions** (proposed, §9 OQ3). A published
definition's hash is Merkle over every same-crate definition it reaches, private ones
included (doc 112 §3), so a private edit that changes what a published function does still
moves that function's line. Private definitions' hashes are computed on demand and cached
under `target/`, where #538 and `diff --semantic` read them. This keeps doc 112 §5's
objection small. A behaviour edit moves one line per published definition that reaches it,
in the same crate's interface file and in the same commit, and that line is the review
signal *"this change alters behaviour here"*.

**Hashes go in their own section, last.** Doc 112 §5 kept hashes out of `.vlt.sig`
because *"folding one into the other would churn every signature line on any body edit"*.
On a line of their own, after every other kind, a body edit shows only in the hash section
and an API change shows in the judgement section. A reviewer reads the API section and skips
the hash section, and that is exactly what a reviewer should do.

### 1.2 What merges, and what stays separate

| Today | 4.0 | Why |
|---|---|---|
| `<file>.vlt.md.sig` | **is** the interface file | it already is the published API (doc 86 §8.3) |
| `<file>.vlt.md.hash` | **merged** as the hash section | Q25 |
| `<stem>.skel.json` | **stays separate, untracked** (proposed, §9 OQ1) | 25.4 MB; its reader is `explain` and the MCP tool, not a dependant; #50 Q5 |
| `<file>.vrs.map` | stays separate | Q25: its reader is diagnostics |
| `target/voltaic/sigs/*.vlt.sig` | same format and version, still an untracked cache | the reader is shared; the file name gains the interface major (§1.7) |

### 1.3 The format, and its version

Text, one fact per line, source order within each kind, kinds in the table's order, no
timestamps, no paths, single-space separated (doc 98 §10.1's correction stands):

```
# voltaic interface 1.0 — generated, do not edit
edition 4.0
new : &str -> Self @ src shared
peek : Cursor -> Option<char> ! none @ it shared
bump : Cursor -> Option<char> ! none + mut self @ it unique
Cursor.pos field
Cursor.peek method
hash vh1:5b0c… new
hash vh1:9e41… peek
hash vh1:c27a… bump
```

**Version `major.minor`.** The policy is the JSON documents' (`docs/JSON_OUTPUT.md`) and
the skeleton's, applied to lines:

- a **minor** adds a line kind. A reader skips a kind it does not know, and if the file's
  minor is above its own it says so once per file with **`VLT0909`** (warning: *"written by
  a newer voltaic (interface 1.3, this reads 1.1); facts of kinds `unit` were skipped"*).
  That is fact 2's skip with a voice, so a skipped fact that changes the generated Rust
  (a `macro` line, for instance) is never silent;
- a **major** changes the shape or meaning of an existing kind. A reader refuses a major
  above its own with **`VLT0908`** (error: *"`point.vlt.md.sig` is interface 2.0, and this
  voltaic reads 1.x; build with voltaic ≥ 4.N or regenerate it"*). This is #529's third
  criterion;
- a file with the 3.x header is **version 0**, read as a legacy file (§1.7).

The interface major is the thing Q22 freezes (§3.1): **1** for all of 4.x.

**Why a minor at all, and not "any new kind raises the number".** A new kind raising the
major would make every additive fact a seed refresh: the g4 seed would refuse the tree's
tracked interface files during `./bootstrap.sh`. The skip-with-warning keeps fact 2 true,
and the seed's safety net is the one it already has. `fixpoint` and `port` fail if a skipped
fact changed a byte of generated Rust.

### 1.4 The name, and what is tracked

**The extension stays `.sig`** (proposed, §9 OQ2): `<file>.vlt.md.sig`. The file's *name*
in prose becomes "interface file". Every gate keyed on the path keeps working unchanged:
`dependency_sources` in each crate's `moon.yml` (`/crates/<dep>/vlt/**/*.sig`),
`moon_project_graph.rs`, `compile_tree`'s `orphan_sidecars`, `.gitignore`'s non-ignoring,
and `the_consumer_needs_only_the_sidecar`. `AGENTS.md` records what renaming a path does
to gates keyed on it.

**Tracked, per Q25.** The drift gate is the one that exists. `voltaic fmt` writes the file
(header, edition and hash section included) and `fmt --check` / `VLT0901` refuses one that
disagrees with its source. A **merge conflict** in an interface file is never resolved by
hand: `voltaic fmt` regenerates it from the merged source, and `VLT0901` catches a bad
resolution. `CONTRIBUTING.md` gains that sentence.

### 1.5 How a published crate carries it

1. Every manifest's `include` gains `"vlt/**/*.sig"`, and
   `scripts/validate-crate-packaging.sh`'s expected-include text and its archive check gain
   it too.
2. `resolve.vlt.md` stops assuming `<root>/crates/<name>/vlt/`. For an imported crate it
   asks, in order: (a) the workspace layout it reads today; (b) the package directory that
   `Cargo.lock` plus `cargo metadata`'s `manifest_path` give for that crate (a registry
   source under `~/.cargo/registry/src/…`, a git checkout, or a path dependency), then
   `<package>/vlt/`. Only `voltaic sig --import` and the first analysis per lockfile run
   `cargo metadata`; the result is cached under `target/voltaic/` keyed on `Cargo.lock`'s
   bytes, as doc 112 §5 reads the lockfile today.
3. A dependency with interface files is resolved from them. One without them falls back to
   #45's rustdoc import, as today. A Voltaic crate is therefore read through its own
   interface rather than through rustdoc of its generated Rust, which loses the rows, modes
   and refinements.

### 1.6 Gates

- `crates/voltaic-cli/tests/sidecar/` (the existing corpus) re-blessed in the v1 format.
- **The criterion fixture.** `crates/voltaic-cli/tests/interface/two_crates/` is a scratch
  workspace in which `down` builds against `up`'s interface files with `up`'s `.vlt.md`
  **deleted**. Its negative: with `up`'s interface files deleted too, `p.depth` stays a field
  (doc 98 §10.7's pair).
- `interface/newer_major/` refused with `VLT0908`; `interface/newer_minor/` builds with
  `VLT0909` and the same Rust as without the unknown kind.
- `the_seed_reads_every_interface_file`: the g4 seed's reader, run over every tracked v1
  file, yields the same `Sidecar` as the tree's reader restricted to the kinds the seed
  knows. This is fact 2 as a test rather than an assumption.
- A packaged-crate check in `validate-crate-packaging.sh`: every published crate's archive
  lists one `.sig` per `.vlt.md`.
- `release gate §8 item 7`'s *"a crate builds against another's interface files with the
  other's sources absent"*, run from the install.

### 1.7 Migration from 3.x sidecars

- **The compiler's 269 tracked sidecars** are regenerated by `voltaic fmt` in #529's wave 2
  commit, reviewed as a diff that adds the header, the edition line and the hash section and
  changes nothing else. The batch's integrator checks that every judgement, member,
  requirement, refinement and contract line is byte-identical to the v0 file.
- **A version-0 file read by a 4.x reader** is accepted with `VLT0909`'s legacy form
  (*"a voltaic 3 sidecar; run `voltaic fmt` to regenerate it"*), and every line kind it has
  is read as before. **Its template lines are refused** (proposed, §9 OQ11). They are 3.x
  source, and after batch 10 no 4.x parser reads 3.x. The diagnostic names the template and
  the fix: regenerate the dependency's interface with voltaic 4, or `voltaic migrate` its
  source.
- **`.vlt.hash` files** in user projects are reported by `voltaic migrate`, which deletes
  each one in the same run that writes the interface file's hash section. `voltaic hash
  --emit` and `--check` act on the hash section from 4.0, and the plain and `--json`
  outputs are unchanged. The fixture corpus `tests/hash/` keeps its files as **expectations
  of `voltaic hash`'s output** rather than sidecars. They are renamed `.hash.expect` so that
  nothing mistakes them for a format that no longer exists.
- **The dependency-signature cache** is renamed `<crate>-<version>-61-i1.vlt.sig`: the
  rustdoc format, then the interface major. An old cache file is ignored and re-imported,
  which fixes doc 112 §11.5's *"nothing in the cache's name says which voltaic wrote it"*.

### 1.8 The both-spellings phase and the g4 turn

- **#529 starts after G2** (doc 138 §2.2). The turn's gate is byte-identical Rust, and a
  sidecar restructuring during it would make every failure ambiguous. During the turn the
  sidecar stays v0, which is what both the g2 and g4 blobs read.
- **The v0 sidecar is a free second gate for the turn.** It prints Rust-spelled types, so
  migrating a crate from 3.x to 4.0 spelling must leave every line byte-identical **except
  the `|` template lines**, which are source. Proposed for doc 138's batches 7–8: the
  crossing commit regenerates the crate's sidecars and asserts exactly that. The cost is
  nothing beyond `voltaic fmt`, and it catches a rewrite that changes a published judgement
  without changing the Rust (a mode that is inferred differently but prints the same
  borrow).
- **The v1 format keeps every v0 line shape byte-for-byte** and adds only kinds the g4
  seed's reader skips (fact 2). So #529's wave 2 needs **no seed refresh for the format**.
  None of the new lines contains ` : `, and none whose first word lacks a `.` has
  `requires` or `ensures` as its second word. That second condition is a real trap.
  `read_sidecar`'s `contract_line` takes **any** line whose first word has no `.` and
  whose second word is `requires` or `ensures` as a contract, so `hash requires vh1:…` (a
  function named `requires`) or `macro requires` would be misread by the g4 seed as a
  contract on a function called `hash` or `macro`. That is why the hash line puts the
  hash before the name (`hash vh1:… name`) and the macro line puts the name first (`loud
  macro`). `edition 4.0`, `instance Display Square` (a class name is capitalised) and
  `Shape.Circle variant 1` (the member branch accepts only `field` and `method`) are
  skipped as they stand. `the_seed_reads_every_interface_file` holds all of this, with a
  fixture whose published names include `requires` and `ensures`. If wave 2 also changes what the
  compiler emits, that change refreshes the seed as any other would.
- **Templates and editions.** A template is re-parsed in its *defining* file's edition,
  which the `edition` line records (§3.6), so a crate written in a later edition publishes
  templates any 4.x reader of that edition can read.

---

## 2. #531 — enforced semantic versioning

### 2.1 The rule table

`voltaic semver` compares two sets of interface files (one crate, two versions) and names
the smallest bump allowed: **major**, **minor**, **patch** or **none**. Each row is one
fixture pair (the criterion). "Was" is what `sig --semver` does today.

| Change in a published fact | Bump | Was | Note |
|---|---|---|---|
| definition removed | major | breaking | |
| definition added | minor | not breaking | |
| type text changed | major | breaking | textual, so a more general type is also major; errs safe (doc 98 §10.15) |
| effect gained (`io`, `panic`, `fail E`, …) | major | breaking | the ticket's own example |
| effect lost | minor | widening | a caller's inferred row may shrink, which widens it in turn |
| a parameter's mode asks for more (`shared` < `unique` < `owned`) | major | breaking | |
| a parameter's mode asks for less | minor | widening | |
| parameter added or removed | major | breaking | |
| parameter **renamed** only | none | breaking | **change**: modes compared by position (proposed, §9 OQ14); Voltaic has no named arguments |
| field added to a record (`member … field`) | major | not compared | breaks construction and exhaustive record patterns in Rust |
| field removed | major | not compared | |
| method added | minor | not compared | |
| method removed | major | not compared | |
| variant added | major | not published | breaks an exhaustive `match`; minor if the type is `@non_exhaustive` |
| variant removed, or its arity changed | major | not published | |
| instance added | minor | not published | |
| instance removed | major | not published | |
| class requirement added with no default | major | not compared | every instance elsewhere breaks |
| class requirement added with a default, or removed | minor / major | not compared | |
| requirement signature changed | major | not compared | |
| refinement predicate changed | major unless the solver proves the new predicate equivalent | not compared | `voltaic_lattice::Predicate` is linear, so the solver decides; undecided is major |
| `requires` clause dropped / `ensures` added | minor | compatible | as `contract_change` today |
| any other contract change | major | breaking | |
| `@lazy` / `@export` / `macro` changed | major | not published | `@export` is an ABI |
| template source changed, judgement unchanged | patch | not compared | the hash says it moved |
| **only hashes moved** | patch | — | behaviour may differ, the API does not |
| **nothing moved** (no hash, no fact) | none | — | *"no release needed"*, printed as such |
| edition line changed only | none | — | editions interoperate (§3.6) |

The verdict is the largest row that applies. For a crate at `0.y.z` the cargo convention
holds: a major is a `y` bump and a minor or patch is a `z` bump.

### 2.2 The command, and what happens to `sig --semver`

```
voltaic semver <old-dir> <new-dir>        # two trees of interface files
voltaic semver --base <git-rev> [crate]   # old side regenerated from <git-rev>'s source
voltaic semver --check <declared-bump> …  # exit 1 when the declared bump is smaller
voltaic semver --json …                   # {"schema":1,"diagnostics":[],"bump":"minor","changes":[…]}
```

**`--base` regenerates the old interface files from the old source with the current
compiler**, in a scratch checkout. That is the default CI mode, because comparing a file
written by an older voltaic against one written by the current voltaic reports compiler
changes as API changes. Doc 98 §10.18 records that exact case: 3.1 changed the `@` column
for written receivers, and the advice was *"emit the baseline again with 3.1 first"*.
`--base` makes that advice the mechanism. Two directories of files are still accepted, for
a crate whose old source is not to hand. Their majors must match, or the command refuses
with `VLT0908`.

`sig --semver` stays for 4.0 as the one-file form, sharing the rule table, and its fixtures
under `tests/semver/` move under the new command's fixture tree (proposed: kept as aliases
until 5.0, since removing a flag is not an edition matter but is still a user-visible break).

### 2.3 `cargo-semver-checks`

`cargo-semver-checks` compares rustdoc JSON of two versions (`--baseline-rev` and
`--baseline-version` select the old one). It sees what Rust sees in the generated Rust:
trait implementations, visibility, and anything that leaks through a type's private fields.
It cannot see effect rows, refinements, contracts or a mode that the source never wrote.
`voltaic semver` sees those and cannot see what leaks through private fields.

**Proposed: CI runs both and takes the larger verdict** (§9 OQ12). The tool is a CI step and
not a dependency of any crate, so `AGENTS.md`'s *no implied dependency* (about generated
code) is untouched. `voltaic semver` does not shell out to it, so a user without it still
gets the Voltaic half.

### 2.4 Gates

- One fixture pair per row of §2.1 under `crates/voltaic-cli/tests/semver/<row>/`
  (`before/`, `after/`, `verdict`), run by `every_rule_has_a_fixture_and_its_verdict`.
- `--base` against a two-commit scratch repository.
- `--check`'s exit status for a declared bump that is too small, enough, and too large (the
  last is allowed: a bigger bump than needed is never refused).

### 2.5 Where it runs

- `voltaic semver --check` in `.github/workflows/publish.yml`, before `cargo publish`, with
  `--base` set to the previous release tag and the declared bump read from the version
  change. Per Q29 it is **armed from the first 4.x minor**. On the 4.0.0 release the step
  runs in report-only mode, because 3.1.0's source is 3.x and no 4.x compiler regenerates
  its interface (Q5). That is the same fact Q29 rests on, now with a mechanism.
- `cargo-semver-checks --baseline-rev <previous tag>` in the same job, armed at the same
  time.

### 2.6 Migration, both spellings, the turn

None of the three applies. The command lands in batch 12, after G2, compares 4.x with 4.x,
and is armed from 4.1. A 3.x crate's maintainer who wants a verdict across their own 3 → 4
migration gets *"no comparison across a migration"* with `VLT0908`'s version-0 wording,
which is the truth.

---

## 3. #532 — the surface freeze and the edition marker

### 3.1 What is frozen, and for how long

**For all of 4.x**, until a 5.0.0 says otherwise in its own policy:

| Frozen (Q22) | What that means | Not frozen |
|---|---|---|
| **syntax** | a file that parses under 4.y parses under every 4.z, z > y, in the same edition | additions: a new spelling that was an error before (doc 141 Q3's field pun is the example) |
| **meaning** | a program that builds under 4.y builds under 4.z and does the same observable thing | **the bytes of the generated Rust** (Q22), so #538, #539 and #537 stay minor |
| **diagnostic codes** | a `VLTnnnn` once shipped keeps its meaning and is never reassigned (already `code.vlt.md`'s rule); a retired code stays listed as retired | message text, help text, notes; adding a code |
| **interface format** | major **1** throughout 4.x (§1.3); minors add kinds | adding a kind |
| **JSON documents** | `schema: 1`, `voltaic-sig/1`, `"skeleton": 1`: the additive rule they already state (proposed, §9 OQ10) | adding a field |

**What "meaning" includes, precisely.** Lattice is not a type checker (`AGENTS.md`); what
it infers is written into the Rust. So an improvement to inference that makes a program
that used to fail build is an addition. One that changes the judgement of an *unchanged*
published definition changes its interface file. That is a widening (minor-compatible) or
a narrowing, and **a narrowing for unchanged source is allowed only in a new edition**
(proposed, §9 OQ4). Without this, a voltaic upgrade could make `voltaic semver` call a
user's untouched crate broken.

### 3.2 The edition marker

**Where it is written** (proposed, §9 OQ8):

1. a file-level attribute, `@!voltaic.edition "4.0"` (doc 141's 4.0 path spelling), or
2. the crate's `Cargo.toml`, `[package.metadata.voltaic] edition = "4.0"`, as the default for
   every file of the crate;
3. **neither written means `4.0`, forever.** No 4.0 file ever needs a marker, so the freeze
   costs the existing corpus nothing, and Rust's mistake of a missing `edition` key meaning
   the oldest edition is not repeated.

The file attribute wins over the crate's default, so a crate can cross one file at a time,
which is how the turn crosses one crate at a time (doc 138 §4.2). A single-file program
(`voltaic build x.vlt.md`) has no `Cargo.toml` and uses the attribute.

**The edition is named after the release that introduced it**: `4.0` is the frozen surface,
and a later one is the minor that shipped it (for example `4.3`). The name tells a reader
the oldest voltaic that reads the file. Years were considered and rejected because
Voltaic's releases are not annual.

An unknown edition is **`VLT0152`** (error: *"edition `4.7` is newer than this voltaic
(4.3), which reads 4.0 and 4.3"*). Like every other inner attribute it must come before the
first item.

### 3.3 Dispatch, and what it costs

The lexer and parser take an `Edition` value from the driver, which reads it from the
attribute, else the manifest, else `4.0`. An edition may differ from the previous one in
exactly three places, and **nowhere else**:

1. the keyword table (`crates/voltaic-lexer/vlt/keyword.vlt.md` becomes one table per
   edition, each defined as the previous plus or minus a list);
2. a parser branch guarded by `edition >= E`, each one registered in one page,
   `crates/voltaic-parser/vlt/edition.vlt.md`;
3. a lowering guarded the same way and registered in the same page.

`every_edition_difference_is_registered` (a new test) fails on an `Edition` comparison
anywhere outside those three places. That bounds the cost of reading every edition: it is
the length of one page and not a property of the whole parser. **Every 4.x reads every
edition 4.x has shipped**. A 5.0.0 may drop old editions, and says which in its own policy.

**tree-sitter and the highlighters** read the union of every edition's syntax, since a
grammar cannot dispatch on a marker it has not parsed yet. A keyword that one edition
reserves and an older one allows is highlighted as a keyword in both. That is a cosmetic
limit and stated as one.

### 3.4 The test-only edition (Q23)

`4.0` is the only real edition in 4.0.0, and the criterion needs *"a file marked with an
older edition still builds after a newer one exists"*. The test edition is called
**`test`** and differs from `4.0` in one registered place:

- it reserves the word `probe`, which `4.0` allows as a name.

So `crates/voltaic-cli/tests/edition/` holds:

- `older.vlt.md`, unmarked (so `4.0`), binding `probe = 1`, which builds and runs;
- `newer.vlt.md`, `@!voltaic.edition "test"`, the same body, refused with the reserved-word
  diagnostic and its help;
- `migrated.vlt.md`, the output of `voltaic migrate --edition test` on `older.vlt.md`, with
  `probe` renamed, which builds and prints the same thing.

All three parts of the mechanism (marker, dispatch, migration rewrite) are exercised before
a real second edition needs them. **`test` is accepted only when `VOLTAIC_TEST_EDITION=1` is
set**, and is otherwise `VLT0152`, so no user can write it. The edition page lists it with
that condition.

### 3.5 Editions and seed generations (Q24)

- **Editions are for user code.** A later edition is a minor release with a `voltaic
  migrate --edition` rewrite gated, like the turn, on byte-identical generated Rust.
- **Seed generations are for the compiler's source**, and after the freeze **no new
  generation is needed within 4.x**. A compiler reads every edition, so adopting a new one
  in the compiler's own `.vlt.md` is an *addition* from the seed's point of view. A g4
  chain refresh carries it, exactly as `SEED.md` says of additions today. `seed/GENERATION`
  stays `g4` for every crate throughout 4.x, and the edition the compiler is written in is
  read from its own markers.
- **The compiler's source is in the newest edition only** (Q24). Proposed gate:
  `the_compiler_is_written_in_the_newest_edition` in `voltaic-cli/tests/`, which reads every
  crate's manifest default and every file marker. The order for adopting a new edition in
  the compiler is: ship the edition → refresh the seed so it reads it → migrate the crates
  with `--edition` → bump the manifests, in one PR per crate, as in doc 138 batches 7–8.

### 3.6 Editions and the interface file

The interface file records its source's edition (`edition 4.3`). Every other line kind is
Rust-spelled and edition-free, so files of different editions interoperate through their
interfaces with no translation. Templates are re-parsed in the edition their line records,
and a downstream reader that does not know that edition refuses the template with `VLT0152`,
naming the dependency.

### 3.7 Gates

- `tests/edition/`'s three files, above.
- `every_edition_difference_is_registered`, `the_compiler_is_written_in_the_newest_edition`.
- `ui/edition_unknown.vlt.md` (`VLT0152`), `ui/edition_after_item.vlt.md`.
- The policy page: `docs/STABILITY.md` (new), linked from `README.md`, `docs/RELEASING.md`
  and the book, and quoted by the release notes. It holds §3.1's table and §3.5's rule.

### 3.8 Migration, both spellings, the turn

- **No migration for users.** An unmarked file is `4.0`, so nothing is rewritten. 3.x is
  not an edition and never becomes one. It reaches 4.0 through `voltaic migrate` (Q5), and
  `docs/STABILITY.md` says so in its first paragraph, because *"4.0 is the freeze"* would
  otherwise read as *"3.x code keeps building"*.
- **The window's spellings are not frozen.** The freeze starts at the 4.0.0 release
  commit, not at G1, so a deviation found in batches 7–10 is still a free change (doc 138
  Q4). **Codes allocated during the window** (docs 139–141's `VLT0146`–`VLT0149`,
  `VLT0502`, …) are frozen at release with everything else, so batch 16's regrade of
  `docs/STATUS.md` must list every code shipped in 4.0.0, and that list is what "frozen"
  points to.
- **The mechanism lands in batch 15**, after G2 and the removals (#536, #527), because the
  edition it marks is the surface those leave. The compiler's own source carries no marker
  (absent means `4.0`), so the batch changes no generated Rust and needs no seed refresh.
  `the_seed_reads_every_interface_file` and `fixpoint` confirm both.

---

## 4. #534 — `voltaic refactor` and `voltaic diff --semantic`

### 4.1 The refactorings (the list the owner approves)

| Refactoring | Certificate (what the tool proves before it writes) | In 4.0 |
|---|---|---|
| **rename a local** (parameter, binding, lambda or pattern binder) | the generated Rust is identical up to the substitution `new → old` within the definition's Rust; every hash unchanged (locals are α-normalised, doc 112 §2.4) | yes |
| **rename a private top-level definition** | the crate's Rust is identical up to `new → old` applied to identifier tokens; hashes of it and its dependants move, which the report lists as *renamed* | yes |
| **rename a published definition** | as above across every file of the **workspace** that imports it, which the CLI edits and the LSP cannot (fact 9); the interface diff is *removed `old`, added `new`*, so the report says **major** | yes |
| **move a definition to another file of the crate** | every item's Rust is identical except `use` lines and the path qualifiers of the moved name; then `voltaic check` passes (privacy is rustc's to judge, so the certificate needs rustc here) | yes |
| **reorder definitions in a file** | hashes identical (`same/order`), and the file's Rust items are the same multiset | yes |
| **extract a function / inline a function** | **none available.** The Rust necessarily differs in structure, and proving that two different Rust programs behave alike is an equivalence checker, which Voltaic does not grow (`AGENTS.md`: every check rustc can make, rustc makes) | **no** (proposed, §9 OQ9) |

**"Identical up to a substitution", defined.** Both versions are emitted by the in-tree
compiler. The new Rust is lexed into tokens (comments dropped). `new` is replaced by `old` in
identifier tokens only, the result is compared token for token with the old Rust, and the
substitution is **refused unless it is invertible**. `new` must not already occur as an
identifier token anywhere in the unit's old Rust, or a collision could make two different
programs compare equal. A string literal or a `rust` block that spells `old` is
`VLT0716` (*renaming would miss a use*), as in the LSP.

Every refusal is coded: the LSP's `VLT0713`–`VLT0716` for the shared cases, and
**`VLT0717`** (*"the refactoring changed the generated Rust beyond the substitution"*,
naming the first differing line) for a failed certificate. It never writes a partial edit
(the migrator's rule).

### 4.2 Command

```
voltaic refactor rename <path>:<line>:<column> <new>   # or <crate::module::name> <new>
voltaic refactor move <crate::module::name> <file>
voltaic refactor reorder <file> <name>…
voltaic refactor … --dry-run                          # print the edit and the certificate
voltaic refactor … --json
```

`--json` is the shared document plus a `refactor` key: `kind`, `files` (each `path` and
`written`), and `certificate` (`rust`: `identical` or `identical-up-to`; `substitution`;
`hashes_unchanged`; `hashes_moved`; `interface` with `removed` and `added`; `semver`). This
is #38's document shape (`docs/JSON_OUTPUT.md`), so review tooling reads one format.

### 4.3 `voltaic diff --semantic <base>`

For each definition in the files that differ between `<base>` (a git revision) and the work
tree, both sides are hashed **with the current compiler**, the base side from a scratch
checkout. A hash computed by one compiler on both sides is always comparable, so a `vh`
tag bump (§4.5) never invalidates a diff. Each definition is then classified:

| Row | Meaning |
|---|---|
| `unchanged` | text changed, hash identical: layout, comments, local names, `$`/parentheses, import form. **What a reviewer may skip** |
| `renamed old → new` | a removed and an added definition whose normalised trees are equal under the name substitution |
| `changed` | the hash moved |
| `added`, `removed` | |
| `api` | its judgement or another published fact changed: the §2.1 row and its bump |

**What "provably" covers, stated in the output's header**: equal hashes mean the same
normalised tree reaching the same same-crate definitions, so **the program does the same
thing under the same compiler and dependencies**. They do not mean rustc gives the same
verdict, because fact 8 holds here too: a renamed local can trip a lint. They say nothing
about text inside a `rust` block beyond its bytes. `--json` is the shared document plus
`definitions` (`file`, `name`, `row`, `before`, `after`, `bump`).

### 4.4 Gates

- `crates/voltaic-cli/tests/refactor/<kind>/` per row of §4.1: input, command,
  expected output tree, expected certificate. `refused/` holds one case per refusal code,
  including a substitution that is not invertible and a move that rustc refuses.
- `crates/voltaic-cli/tests/diff_semantic/`: a two-commit scratch repository per row of
  §4.3; the criterion *"lists definitions whose text changed and whose hash did not"* is the
  `unchanged` row.
- The LSP's rename and `refactor rename` share `uses_at`. A test asserts that the two make
  the same edit on every LSP rename fixture that the LSP accepts.

### 4.5 Both spellings, the g4 turn, and a requirement on the turn's rewrites

`refactor` lands in batch 11, after G2, so it never sees two spellings. The turn still
matters to it for one reason. **Each 4.0 rewrite should leave every hash unchanged**, as
doc 112's ruling 2 already requires of `voltaic fmt` and `migrate --imports`. If it does, the
turn gains a third identity gate beside the Rust and the v0 sidecar (§1.8), `vh1` survives
4.0, and every `diff --semantic` across the migration commit reads `unchanged`. Proposed for
doc 138's batch 1 A (the turn plan) and for each surface ticket's rewrite page:

| Rewrite | Hash-preserving by construction? | What normalisation must do if not |
|---|---|---|
| #509/#510 `f ()` → `f!`, macro calls | yes, if both parse to one `Call` node | (the parser's job) |
| #506 `&&`/`\|\|`/`!` → `and`/`or`/`not` | yes, same operator nodes | — |
| #507 bare lambdas | yes, same `Lambda` | — |
| #512 dotted paths | **yes**: paths stay `::`-spelled inside (doc 141 §1.4) | — |
| #515 records | if construction lowers to the 3.x node | otherwise normalise to it |
| #518/#519/#520 written `mut`/`move`/`async` dropped | no: the tree carries the written marker | drop the written marker (it never changes behaviour) |
| #511 `:=` → `=` in an inner scope | no: `Assign` against `Binding` | apply the depth rule before hashing; it is syntactic |
| #526 `return`/`continue` | no: a guard is a different tree | none. That rewrite's gate is tests, not identity (doc 138 §3.5) |

If any row cannot be made hash-preserving, the tag moves to `vh2` **once**, at G2, before
#529 publishes hashes in a tracked file (proposed, §9 OQ13). Never bumping the tag again
within 4.x is part of what §3.1 freezes in spirit, though not in letter: the tag is not on
Q22's list.

---

## 5. #538 — skipping rustc

### 5.1 Where rustc actually runs (fact 7)

| Command | Runs rustc today? | What #538 does |
|---|---|---|
| `voltaic build` | no | nothing: there is nothing to skip |
| `voltaic gen` | no; cargo runs it afterwards | nothing (§5.4) |
| `voltaic check <file>` | yes, `rustc` on the emitted Rust | **skip** |
| `voltaic check` in a Cargo project | yes, `cargo check` | **skip** |
| `check --watch`, `watch` | yes, per change | **skip** (this is the edit loop the benchmark measures) |
| `voltaic cargo-check` | yes, `cargo check` | **skip**, same key as the project case |
| `voltaic test` | does not exist | §5.6 |

### 5.2 Why the key is not the definition hashes

Fact 8. The hashes are invariant under exactly the edits (renaming a local, changing a
binder's case) that change rustc's verdict through its lints, and the compiler's own gate
runs `-D warnings`. They are also blind to file-level items that are not part of any
definition, such as an inner attribute. So the skip keys on **what rustc reads**:

> the **token stream** of every Rust file rustc will be given, with `//` and `/* */`
> comments and whitespace removed, and doc comments (`///`, `//!`) **kept**, because rustc
> reads them (`missing_docs`, rustdoc lints).

This is sound by construction: two inputs with the same token stream and the same
toolchain, flags and dependencies get the same verdict from rustc. And it meets the
ticket's acceptance: reformatting or editing a `--` comment leaves the tokens alone, and
changing a literal changes them. The one deviation from the criterion's wording is that
**editing a doc comment does run rustc**, because rustc reads it (proposed, §9 OQ7).

The hashes keep two jobs here. They explain a skip (`--explain-skip` prints the
`diff --semantic` of the edit), and they key test reuse (§5.6), where behaviour and not
rustc's verdict is the question.

**Consequence for doc 138's graph.** The edge *"#529 → #538 (hashes move into the interface
file)"* no longer holds for the rustc skip. Only test reuse needs published hashes.
Proposed: the integrator corrects §2.1 in place with this document as the evidence, and
batch 13's slot is unaffected.

### 5.3 The key, and what invalidates it (the list the owner approves)

BLAKE3 over length-prefixed fields, as `cache_key` does:

1. the normalised token stream of every emitted `.rs`/`.vrs` the run gives rustc;
2. the **raw bytes** of every other file in the package that cargo may read: hand-written
   `.rs`, `build.rs`, `Cargo.toml`, plus `Cargo.lock`;
3. for each workspace path dependency, its own key, recursively. Not its interface file:
   rustc's verdict on a dependant can depend on a dependency's private field types (auto
   traits), which no interface carries;
4. `Fingerprint::current` (the voltaic binary, doc 15 §1.1);
5. `rustc --version --verbose` in full (commit hash and LLVM version);
6. the arguments voltaic passes to rustc or cargo, the target triple, the profile, the
   features, and the values of `RUSTFLAGS`, `CARGO_ENCODED_RUSTFLAGS`, `RUSTC_WRAPPER`,
   `CARGO_TARGET_DIR` and every `CARGO_CFG_*`/`CARGO_FEATURE_*` in the environment;
7. **a package with a build script other than voltaic's own** (`compile_dir`'s) is never
   skipped: a build script may read anything.

**The store** is one record per unit (the file, or the package's `Cargo.toml` path) under
`target/voltaic/check/`, holding the last key whose rustc run was **clean**. A hit is the
current key equal to that one. That is one small file per unit, which needs no eviction.

**Only a clean outcome is reused.** A run with any rustc diagnostic is not recorded. Its
positions belong to the old line numbers, and a comment edit moves lines, so replaying
it would point at the wrong place. Skipping only clean runs gives up nothing worth having,
because a run with warnings is one the user is about to edit again.

### 5.4 A comment-only edit (RESEARCH 2)

The `.vrs` (or `gen`'s `.rs`) **is rewritten**, because comments reach the generated
file (`AGENTS.md`) and it is a human-facing artifact. rustc is not run. In the Cargo
flow the rewritten `.rs` has a new mtime and cargo will run rustc on its next own build.
Voltaic does not lie to cargo (no restored mtimes). The skip is in `voltaic check`'s
decision not to call `cargo check`, and nowhere else.

### 5.5 How a wrong hit is detected (RESEARCH 4)

- doc 15's principle holds unchanged: a miss runs rustc verbatim, a hit changes nothing but
  time, and no code path acts on `was_cached` except the reporter;
- `--no-skip` and `VOLTAIC_NO_SKIP=1` force the run; CI starts from a clean checkout and has
  no store, so CI never skips;
- **`--verify-skip`** runs rustc on a hit as well, and if rustc reports anything, it
  prints an internal error naming the key's fields. A nightly CI job runs the edit-loop
  fixtures under it.

### 5.6 Test reuse (wave 3)

There is no `voltaic test` to reuse results in (fact 7). The design is still recorded, so
that the owner can choose between doing it in 4.0 and deferring it (proposed: defer to a 4.x
minor, §9 OQ6):

- the key per `test "…"` is its `vh` hash (Merkle over the crate), the published hashes of
  every upstream workspace definition it reaches (read from the upstream interface files:
  this is what #529's hash section is for), `Fingerprint::current` and the toolchain;
- **only a test whose effect row is empty, or `panic` alone, is reusable.** `io`, `mut`
  state outside the test, time, randomness, environment, a `rust` block or an unknown row
  make it always-run. The row is Lattice's (RESEARCH 3);
- a hand-written `#[test]` in Rust is never reused;
- the runner would be `voltaic test`, a thin wrapper over `cargo test` passing `--skip
  <name> --exact` for each reusable pass, and it would still pay rustc unless §5.3 also hits.

### 5.7 Gates and the measurement

- `crates/voltaic-cli/tests/skip/`: for each fixture, edit, run `voltaic check`, and assert
  through the reporter (doc 15 §10.1's split) that rustc **did not** run after a reformat, a
  `--` comment edit and a local rename *with no lint*; **did** run after a literal change, a
  doc-comment edit, a local renamed to trip `non_snake_case`, a `RUSTFLAGS` change, a
  `Cargo.lock` change, and a new voltaic binary; and that a run with a warning is never
  reused.
- The behaviour-unchanged half: every `check` fixture gives identical output with the store
  deleted, warm, and corrupted (doc 15's criteria 1, 4 and 5 again).
- `benchmarks/REPORT.md` gains an *edit loop* table: `check --watch` on
  `examples/cargo-project` and on one compiler crate, comment edit and literal edit, before
  and after, median of 10.

### 5.8 Migration, both spellings, the turn

The store is untracked and new, so there is nothing to migrate. Batch 13 is after G2, so no
second spelling exists. The key is the emitted Rust, which is edition-blind, so a later
edition needs nothing from #538.

---

## 6. Order and ownership within doc 138's phase 4–5

Unchanged from doc 138 §3.6–3.7, with three corrections this document proposes:

| Batch | Ticket | Change |
|---|---|---|
| 11 A | #529 | adds `scripts/validate-crate-packaging.sh` and every `Cargo.toml`'s `include` (already listed), `crates/voltaic-driver/vlt/resolve.vlt.md` (the registry lookup, §1.5), and `CONTRIBUTING.md`'s merge sentence |
| 12 B | #531 | adds `crates/voltaic-lattice/vlt/sidecar.vlt.md`'s `compare` (the rule table extends it), which batch 11 A also edits: **B starts after A merges** |
| 13 B | #538 | depends on G2 only, not on #529 (§5.2); test reuse, if the owner keeps it in 4.0, depends on #529 |

---

## 7. Diagnostics introduced, for the integrator

Numbers are proposals; the integrator allocates across docs 139–143. `VLT0908` onward and
`VLT0717` onward are free on `9bfb6bce`; `VLT0152` is free after docs 139–141's
allocations.

| Code | Ticket | Severity | Meaning |
|---|---|---|---|
| `VLT0908` | #529 | error | an interface file of a newer major, or two interface files of different majors compared |
| `VLT0909` | #529 | warning | an interface file of a newer minor (kinds skipped, named), or a version-0 (voltaic 3) file |
| `VLT0152` | #532 | error | an unknown edition, or the edition attribute after the first item |
| `VLT0717` | #534 | error | a refactoring's certificate failed: the Rust changed beyond the substitution |

`VLT0901` (stale interface file) is unchanged in number and gains the header and the hash
section in what it compares.

---

## 8. Migration-guide entries (Q27)

| Change | Voltaic 3 | Voltaic 4 | Rewritten by |
|---|---|---|---|
| #529 | `# voltaic 2 signature sidecar` `.sig` files; `.vlt.hash` sidecars | `# voltaic interface 1.0` `.sig` files with a hash section; no `.vlt.hash` | `voltaic fmt` regenerates the interface files; `voltaic migrate` deletes `.vlt.hash` |
| #529 | sidecars not published | `vlt/**/*.sig` in `include` | **manual**: add it to each published crate's manifest (`voltaic new` writes it) |
| #531 | `voltaic sig --semver old.sig` | `voltaic semver --base <rev>` (the old form stays) | none |
| #532 | none | `@!voltaic.edition "…"` when a later edition exists; none for 4.0 | none |
| #534 | none | `voltaic refactor`, `voltaic diff --semantic` | none |
| #538 | none | `voltaic check` skips rustc on an unchanged token stream; `--no-skip` | none |

---

## 9. Open questions, each with a recommendation

- **OQ1. Q25 says merge the skeleton; #50's Q5 ruled it never folded in.** The skeleton is
  25.4 MB for the compiler, post-specialisation, includes private functions, and has no
  reader among dependants. *Recommend:* read Q25 as merging the signature and hash sidecars,
  with the skeleton staying an untracked build output as #50 ruled. If the owner meant it
  literally, the cost is about 25 MB of tracked JSON regenerated on every body edit, and
  §1.3's format would need a JSON section.
- **OQ2. The interface file's extension.** *Recommend:* keep `.sig` (§1.4). The gates keyed
  on it are many and `AGENTS.md` records what moving a path does to them. A new name buys a
  word in prose and nothing a header cannot say.
- **OQ3. Which hashes are tracked.** *Recommend:* published definitions only, in a final
  section (§1.1). Every definition's hash would make every private edit a tracked-file
  change, which is doc 112 §5's objection at full strength.
- **OQ4. A voltaic upgrade that changes an unchanged crate's interface.** *Recommend:*
  allowed in a minor when it adds facts or widens a judgement; a narrowing for unchanged
  source only in a new edition (§3.1). Doc 98 §10.18's `@`-column change would then have
  needed an edition, or a `--base` comparison that hides it, which is what §2.2 does
  anyway.
- **OQ5. The rustc skip's key.** *Recommend:* the Rust token stream with doc comments kept,
  not the definition hashes (§5.2), and doc 138 §2.1's #529 → #538 edge corrected for the
  check skip.
- **OQ6. Test reuse needs a `voltaic test` that does not exist.** *Recommend:* defer #538's
  wave 3 to a 4.x minor (an added command is allowed by the freeze). The check skip meets
  every acceptance criterion the ticket lists. A cached test pass is the riskiest cache in
  the set, and it deserves its own ticket with its own owner gate.
- **OQ7. A doc-comment edit runs rustc.** The criterion says *"editing a comment does not
  run rustc"*. *Recommend:* accept the narrower reading: a `--` comment does not, a doc
  comment does, because rustc reads it.
- **OQ8. Where the edition is written, and its name.** *Recommend:* file attribute over
  crate metadata over the default `4.0`, which never needs writing; editions named after
  the release that introduced them (§3.2).
- **OQ9. Extract and inline.** *Recommend:* not in `voltaic refactor` for 4.0. No certificate
  exists without an equivalence checker, and the charter forbids growing one. An uncertified
  LSP code action could come later and would say plainly that it is uncertified.
- **OQ10. Are the JSON documents frozen?** Q22 does not name them. *Recommend:* yes, under
  the additive rule each already states, listed in `docs/STABILITY.md`. That costs nothing
  and tells MCP and editor clients what they may rely on.
- **OQ11. Templates in a voltaic 3 crate's sidecar.** *Recommend:* refuse them with a
  diagnostic naming the fix (§1.7), rather than keeping a 3.x template parser alive in 4.x.
  Outside this repository no published crate is known to carry sidecars at all (fact 3), so
  the expected count is zero.
- **OQ12. `cargo-semver-checks`.** *Recommend:* CI runs it beside `voltaic semver` and takes
  the larger verdict (§2.3); voltaic neither links nor invokes it.
- **OQ13. The hash tag across the turn.** *Recommend:* make each 4.0 rewrite hash-preserving
  (§4.5's table). If one cannot be, bump to `vh2` once at G2, before #529 tracks any hash,
  and not again in 4.x.
- **OQ14. A renamed parameter in `semver`.** *Recommend:* compare modes by position, so a
  parameter rename alone is `none`. Today it is breaking (doc 98 §10.15), and nothing at a
  call site can observe it.

---

## 10. What this document does not claim

- It does not claim the hash normalisation table in §4.5 is achievable for every row; each
  surface ticket's rewrite page decides that, and OQ13 is the fallback.
- §1.5's registry lookup has not been prototyped. `cargo metadata`'s `manifest_path` is
  the documented field for a package's location, but the cost per analysis is unmeasured
  and wave 3 measures it.
- The counts in §0 (269 and 312 tracked sidecars, 32 hash files) are `git ls-files` at
  `9bfb6bce`. The 25.4 MB skeleton figure is doc 120 §7's measurement from 2026-12-19, not
  re-measured.
- Nothing here reserves a plan number.
