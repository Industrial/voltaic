# Releasing Voltaic

A release is a pushed `v*` tag. [`.github/workflows/publish.yml`](../.github/workflows/publish.yml)
does the rest: it runs the gate, packages, attests, publishes to crates.io,
verifies what crates.io serves against the attestation, and creates the GitHub
Release.

**Voltaic is not distributed through nixpkgs.** The submission was declined by
their maintainers, so there is no downstream bump to automate and no
`nix/nixpkgs-package.nix` to keep in step. `flake.nix` in this repository is the
Nix delivery path, it builds from the seed, and it needs nothing from a
release.

## The surface freeze

From 4.0.0 a release keeps [`docs/STABILITY.md`](STABILITY.md): the syntax, the meaning of
a program, the diagnostic codes and the interface file's major version are frozen for all of
4.x; the bytes of the generated Rust are not. Release notes quote that page. Before tagging:

- **A surface change is a new edition, not a break.** A change that would make a file that
  built under the last release stop building, in the same edition, cannot ship in 4.x. Ship
  it as a new edition named after the release (`4.3`), registered on the two edition pages
  the policy names, with its `voltaic migrate --edition` rewrite, and list it in the release
  notes and `CHANGELOG.md`.
- **No shipped diagnostic code changes meaning.** A code may be added or retired; a retired
  one stays listed. `docs/STATUS.md`'s list at the release commit is what is frozen.
- **The interface file stays major 1.** A new line kind is a minor bump of the format.
- **A narrowed judgement for unchanged source is an edition change.** If a release makes an
  untouched crate's interface file narrower, it belongs behind a new edition.

## The translation-validation gate

A silent drop of a source construct is release-blocking (#42, #329). Four
tests stand between a change and a release, and none of them may be weakened to
get green:

- `generated_snapshot` pins the generated Rust of every `.vlt` outside
  `examples/` and the crates' own `vlt/` in `tests/snapshots/generated_rust.txt`.
  A diff there is a change to what the emitter writes: review it line by line,
  and treat a vanished item, derive or clause as a bug, not as churn. Regenerate
  with `VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test generated_snapshot`
  (the run then fails once so the diff is reviewed), and commit the file.
- `examples` pins `tests/golden/*.vrs` the same way
  (`VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test examples`).
- `fmt_roundtrip` requires `build(fmt(x)) == build(x)` over the corpora.
- `rustc_oracle` requires rustc to accept what the emitter writes for every
  program Voltaic accepts.

## Cutting a release

1. Bump `[workspace.package] version` in the root `Cargo.toml`, **and the
   matching versions in `[workspace.dependencies]` in the same file.** cargo
   does not allow `version.workspace = true` inside
   `[workspace.dependencies]`, so that is the one place the version is written
   twice; `scripts/validate-crate-packaging.sh` fails if the two drift, which is
   the only reason a second copy is tolerable. Update `CHANGELOG.md`.

   **It was written in four places until 0.2.0, and the other two were found by
   the bump failing.** `voltaic-lattice` pinned `voltaic-ast` and `voltaic-diag`
   with literal versions instead of `.workspace = true` — every other crate uses
   the inherited form — and `voltaic-seed`, `mdbook-voltaic` both set their own
   `version` and `edition` literally. `cargo update` is what caught it:
   *"failed to select a version for the requirement `voltaic-ast = "^0.1.1"`…
   candidate versions found which didn't match: 0.2.0"*. All four now inherit,
   so the two copies this step describes are the only two that exist. Run
   `grep -rn --include=Cargo.toml '<old version>' .` after a bump; a literal
   that survives is this.
2. Run the gate locally:

   ```bash
   ./scripts/validate-crate-packaging.sh    # order, dependency rules, packaging
   moon run :test                            # the same gate CI runs
   ```

3. Merge to `main`, then tag the merge commit and push the tag:

   ```bash
   git tag -a v0.1.0 -m "v0.1.0"
   git push origin v0.1.0
   ```

To rehearse, run the workflow by hand (Actions → Publish to crates.io → Run
workflow) with **Dry run** checked. A dry run packages and attests everything,
runs `cargo publish --dry-run` over the whole order, checks the packages against
the attested digests and runs `slsa-verifier` on them. It uploads nothing,
and creates no release. A run *without* **Dry run** must be
dispatched on a tag ref.

## Releasing 4.0.0

4.0.0 is a generation turn as well as a version, so it takes these steps on top of the
ones above, in this order. [`docs/138 - Voltaic 4 Plan of Plans.md`](<138 - Voltaic 4 Plan of Plans.md#8-the-release-gate-for-400>)
§8 is the full release gate, and its steps are not repeated here.

1. **Every 4.0 ticket is closed or listed.** Each child of #503 is closed, or has a
   `docs/DECLINED.md` row, or is named under *Not yet refused* in `CHANGELOG.md` with the
   owner's agreement that it ships in a 4.x. The 3.x spellings that still build after batch
   10 are listed there and in `docs/MIGRATION.md` §3.12's status tables.
2. **The seed refuses 3.x.** Batch 10's committed `seed/voltaic-g4.wasm` was built before
   the refusal, so it still reads 3.x. Refresh it on `main` in its own commit (doc 138's "g4
   chain refresh"): `moon run :seed-refresh-g4`, then
   `VOLTAIC_UPDATE=1 cargo test -p voltaic-seed --test blob`, recording the previous blob in
   `seed/SEED.md`, and confirm `fixpoint` and `across_the_turn` are green.
3. **Give notice before tagging.** Tell the equilibrium maintainer at least a day before
   `v4.0.0` is tagged (#542): equilibrium ports downstream repositories with agents that
   follow `docs/MIGRATION.md` at the release tag literally, and a release in the middle of a
   port discards their work.
4. **The guide is the release's guide.** In `docs/MIGRATION.md` §3.12, replace the dated
   *Status* paragraph and its two tables with what the release ships, and correct the
   keyword table from #527. The owner reads the guide before the tag (#542's human gate).
   Then run every command in §3.12's *The upgrade, command by command* verbatim against the
   installed 4.0.0 and the published `voltaic-cli` 3.1.0 (doc 138 §8, steps 4 and 5).
5. **The release notes.** Rename `CHANGELOG.md`'s `### 4.0.0 (in progress)` to
   `## [4.0.0] - <date>` under `## [Unreleased]`, drop *(in progress)* wording from its
   opening paragraph, and bump the version as step 1 of *Cutting a release* says.
6. **Then tag** as above. `voltaic-cli` 3.1.0 stays published: the guide installs it beside
   4.0.0 for `voltaic migrate --original`, and the route for 2.0 code goes through it.

## What the workflow does

| Job | What it does |
|-----|--------------|
| `verify-versions` | The tag equals `[workspace.package] version`. Whether every crate *inherits* that version is checked by `validate-packaging`, not here — stating it twice would be two things free to disagree. |
| `test` | `moon run :test`, the same gate `ci.yml` runs, on the tagged tree. |
| `validate-packaging` | `scripts/validate-crate-packaging.sh`: the derived publish order, the dependency rules, that every packaged crate contains Rust, and that each one **compiles from its own archive**. |
| `build` | Checks that the bootstrap is byte-reproducible, then `cargo package --locked` of every published crate in one invocation, one CycloneDX SBOM each. The sha256 of each file is a provenance subject. |
| `provenance` | SLSA Build L3 provenance over those files, via [slsa-github-generator](https://github.com/slsa-framework/slsa-github-generator), signed keylessly with Sigstore. |
| `publish` | `cargo publish --locked` crate by crate in the same order. `.github/scripts/publish-crate.sh` skips a version the crates.io index already has, so re-running after a partial publish resumes at the first missing crate; after each upload it checks the `.crate` cargo uploaded has the attested sha256 and stops the release otherwise. |
| `verify` | Downloads every crate from `static.crates.io`, checks its sha256 equals the subject digest in the signed provenance, and runs `slsa-verifier verify-artifact`. Any mismatch fails the run and no release is created. |
| `release` | GitHub Release with the `.crate` files, the `.cdx.json` SBOMs and `voltaic-<version>.intoto.jsonl`. |

All actions are pinned by commit SHA. The one exception is the SLSA generator, a
reusable workflow that must be referenced by its `@vX.Y.Z` tag because it
verifies its own ref.

## What gets published, and what does not

Fourteen crates, in this order: `voltaic-diag`, `voltaic-dap`, `voltaic-lexer`,
`voltaic-ast`, `voltaic-emit`, `voltaic-lattice`, `voltaic-parser`, `voltaic-ts`,
`voltaic-fmt`, `voltaic-driver`, `voltaic-lift`, `voltaic-cli`, `voltaic-lsp` and
`voltaic-mcp` (the exact order is derived; run `--print-order`). `voltaic-lsp` and
`voltaic-mcp` are binary-only and published so that
`cargo install voltaic-cli voltaic-lsp voltaic-mcp` is the one install line
(Industrial/voltaic#643); `voltaic-mcp` carries `reference/**` in its `include`,
because `tools.vlt` embeds it with `include_str!`. **`voltaic-lattice`
is new in 0.2.0** — it did not exist at 0.1.1 — so that release is the one that
creates it on crates.io. `voltaic-dap` (Industrial/voltaic#43), `voltaic-ts` (#56)
and `voltaic-lift` (#57) are new in 3.0.0 and are published because `voltaic-cli`
depends on them. `voltaic-lean` was published through 2.x and is not part of 3.0.0
(Industrial/voltaic#500 removed the crate).
Don't take the count from here: `./scripts/validate-crate-packaging.sh
--print-order` derives it, and this sentence is a second copy free to drift,
which it did once already.

The order is not written down anywhere — it is derived by topological sort of
the intra-workspace dependencies in `scripts/validate-crate-packaging.sh`, so
adding a crate or changing a dependency reorders it automatically.

`voltaic-bench`, `voltaic-fuzz` and `voltaic-seed` carry `publish = false`; all
three are internal.

Only `voltaic-cli` carries a `readme`. The eight libraries deliberately do not:
there is one README in this repository, a per-crate copy of it would be eight
copies of one paragraph, and `description` plus `repository` plus docs.rs is
what a library's crates.io page actually needs.

## `include` is load-bearing, and this is the thing to know

Every crate under `crates/` is written in Voltaic. The `.vlt` under a crate's
`vlt/` is the source; the `.rs` under its `src/` is generated by the seed and is
`.gitignore`d. `cargo package` enumerates files from git.

So **without an `include` key, `cargo package` ships no Rust at all.** Measured
before the keys were added:

```
$ cargo package -p voltaic-ast --list
Cargo.toml   Cargo.toml.orig   moon.yml   vlt/*.vlt
```

That uploads cleanly. It produces an unbuildable empty shell on crates.io, with
no warning anywhere. An `include` switches cargo from the git listing to a
filesystem walk, which does see the generated tree — and its `src/**/*.rs` glob
also leaves the `.rs.map` source maps behind, which is what you want.

Every manifest's `include` also lists `vlt/**/*.sig`: a crate's interface files
(`docs/INTERFACE.md`) are what a downstream build reads for its types, instances
and templates, so a package without them builds but cannot be imported from
Voltaic (#529). `publish_metadata.rs` checks the key, and the script below checks
the archive.

Two things guard it, because a manifest key that must not be removed and has no
gate on it will eventually be removed:

- `scripts/validate-crate-packaging.sh` reads the built `.crate` and fails if it
  contains no `src/**/*.rs`, or if it contains a `.rs.map`. It reads the archive
  rather than the manifest, because the manifest is not the thing that can be
  wrong.
- `cargo package` keeps verification **on** there, so every archive is extracted
  and compiled. That is the only check proving the bytes build rather than
  merely package. It costs about 17s for the whole set.
- It packages into a **throwaway target directory**, made fresh per run under
  `target/` and removed on exit, and reads the archives from there rather than
  from `target/package/`. cargo treats a registry crate version as immutable,
  and verification stands the siblings up as registry crates, so with the
  shared `target/` a re-run after the code changed under an already-packaged
  version compiled the *earlier* run's rlibs and extracted source. 0.4.0 hit it
  as `E0425: cannot find function sequenced in crate voltaic_emit`, with the
  function in the tree; clearing `target/package` did not help (#96). The fresh
  directory costs a cold build of the external dependencies on every run (a
  whole run took 22-26s from an empty `target/`, measured at 0.4.0), and each
  run leaves one extracted copy of the crates in `~/.cargo/registry/src/`.

### And `--allow-dirty` is required, everywhere

The other half of the same fact, and it is counter-intuitive enough to be worth
stating on its own: **cargo refuses to package this repository without
`--allow-dirty`, even on a spotless checkout at a fresh commit.** The files the
manifests tell it to include are untracked by design, and cargo counts an
untracked file it is about to package as an uncommitted change:

```
error: 5 files in the working directory contain changes that were not yet
committed into git:
  crates/voltaic-diag/src/code.rs
  …
```

So `--allow-dirty` appears in the validator, in the `build` job and in
`publish-crate.sh`. It is not covering for a messy tree.

What it gives up is cargo's refusal to package *genuine* uncommitted edits, and
that is worth keeping. Both the `build` and `publish` jobs therefore assert
`git status --porcelain` is empty first — that command omits ignored files, so
it sees real dirt and not the generated trees. In `publish` it is the last thing
standing between a stray edit and crates.io.

## Reproducibility and the seed

`cargo package` is byte-reproducible for the same tree, `Cargo.lock` and cargo
version, which is what lets `publish` upload the bytes `build` attested: the
workflow pins one toolchain for every job and packages with `--locked`.

Here there is a second dependency, and it is specific to this project. The
packaged tree contains Rust that `./bootstrap.sh` **generated**, and `build` and
`publish` bootstrap independently. If the seed's output were not
byte-reproducible, the two jobs would package different bytes and the digest
check in `publish-crate.sh` would fail with what reads like evidence of
tampering.

`build` therefore bootstraps twice and compares hashes before anything is signed
or uploaded, so that failure arrives early and named. If it ever fires, the seed
is the suspect, not the pipeline.

A packaged crate also embeds a `Cargo.lock` with the checksums of its siblings.
If a re-run meets a sibling that an earlier run published from different bytes,
the per-crate check in `publish` fails rather than releasing an unverifiable
crate. Bump the patch version in that case rather than re-running.

### Changing the surface changes the seed

Anything that changes what the compiler emits or accepts needs
`moon run :seed-refresh` and `VOLTAIC_UPDATE=1 cargo test -p voltaic-seed --test
blob` **in the same commit**, or a clean clone stops bootstrapping. `AGENTS.md`
has the full rule. Note that `:seed-refresh` prints a *cached* size, so check
`git status seed/` and `stat` the file rather than believing its output.

## crates.io authentication

The `publish` job uses the `CARGO_REGISTRY_TOKEN` secret of the `crates-io`
environment; `publish-crate.sh` hands it to cargo via `cargo login` on stdin,
never on the command line. The token can also publish a crate's first version,
so a crate's first version needs no owner step beforehand.

### Secrets and environments to set up

**One secret**, and it is an *environment* secret rather than a repository one,
because the `publish` job declares `environment: crates-io`.

| Name | Where exactly | Needed by | Needed from |
|---|---|---|---|
| `CARGO_REGISTRY_TOKEN` | Settings → Environments → `crates-io` → *Add environment secret* | `publish` | the first release |

`CARGO_REGISTRY_TOKEN` comes from crates.io → Account Settings → API Tokens, with
the `publish-new` and `publish-update` scopes. Scope it to the `voltaic-*` crates
if you like; it needs `publish-new` because the first release creates them.

There was a second secret, `NIXPKGS_PR_TOKEN`, for the job that opened the
nixpkgs version-bump PR. Both are gone: nixpkgs declined the submission, so
there is nothing downstream to bump. **If that secret is still set on the
repository, delete it** — it now grants push access to a fork for no reason, and
an unused credential is the kind that outlives the memory of why it existed.

Protecting the `crates-io` environment is worth doing: Settings →
Environments → `crates-io`, deployment refs limited to `v*` tags plus whatever
branch dry runs are dispatched from.

## If the first release stops partway

Expected, recoverable, and worth knowing before it happens: the first release
creates several new crates in one run, and crates.io rate-limits new-crate
publishes. If it trips, the `publish` job fails with a 429. 0.1.0 created eight;
0.2.0 adds `voltaic-lattice`, so a release that introduces only one or two new
names is unlikely to trip it at all.

Nothing is lost and nothing needs fixing. `publish-crate.sh` checks the
crates.io index before each crate and skips the ones already there, so
**re-running the `publish` job resumes at the first crate that did not make
it.** The same property covers a dropped connection or an expired token.

The one case that is *not* resumable is a digest mismatch — see
*Reproducibility and the seed* above. That one means the bytes changed between
runs, and the fix is a patch version bump rather than a re-run.

## Known rough edges

Stated rather than left to be discovered:

- **The tool pins exist twice.** `.github/actions/setup-voltaic` pins wasmtime,
  tree-sitter and moon; `ci.yml` still carries its own copy in `env:`.
  Converging `ci.yml` onto the action is the obvious follow-up and was
  deliberately not done here: `ci.yml` gates every pull request, and a refactor
  of it cannot be verified from a release change.
- **The rename is not complete, and release notes should not say it is.** The
  project is Voltaic, but the `VLT####` diagnostic codes and the `__vlt_`
  generated-identifier prefix still carry the old name, because each needs its
  own build → regenerate → reseed cycle. A user-visible diagnostic still reads
  `VLT0101`. The `.vlt` and `.vrs` extensions never encoded the old name and are
  unchanged by design.
- **The licence changed to MIT** at the same time as this pipeline landed,
  replacing `CC-BY-SA-4.0`. A root `LICENSE` file now exists; it did not before.
- **`nextest.toml` has never been read, and should be moved — carefully.**
  nextest reads `.config/nextest.toml`; this repository's copy is at the root and
  there is no `.config/` directory, so every test run ever made here has used
  nextest's built-in defaults rather than the `retries = 3`, `fail-fast = 5` and
  `test-timeout = "60s"` the file declares.

  That is why the `watch.rs` timing flake is fatal rather than retried, and the
  `test` job works around it with `NEXTEST_RETRIES: 2` for itself alone.

  Relocating the file is the real fix and was deliberately **not** done here,
  because it is not just a move: `fail-fast = 5` is a boolean in nextest's schema
  (the numeric one is `max-fail`), and `cache`, `[profile.default.run].threads`
  and `capture-output` do not obviously correspond to profile keys either. A
  config nextest rejects stops every test run outright, which is worse than one
  it ignores.

  **Done in #62, as a rewrite rather than a move.** The root file is deleted, and
  `.config/nextest.toml` holds one override: `voltaic-cli`'s `watch` binary is
  retried twice. Every other setting stays at the defaults every run here has
  actually used. The `test` job keeps `NEXTEST_RETRIES: 2`, which covers every
  test in it and takes precedence over the file.

## Verifying a release yourself

```bash
curl -fsSLO https://static.crates.io/crates/voltaic-cli/voltaic-cli-0.1.0.crate
gh release download v0.1.0 -R Industrial/voltaic -p 'voltaic-0.1.0.intoto.jsonl'
slsa-verifier verify-artifact voltaic-cli-0.1.0.crate \
  --provenance-path voltaic-0.1.0.intoto.jsonl \
  --source-uri github.com/Industrial/voltaic --source-tag v0.1.0
```
