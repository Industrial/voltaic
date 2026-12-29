# Stability: the surface freeze and editions

**Voltaic 4.0 is the freeze, and Voltaic 3 code does not build under it unchanged.** 3.x is
not an edition and never becomes one: a 3.x file reaches 4.0 through `voltaic migrate`
([`MIGRATION.md`](MIGRATION.md)). From the 4.0.0 release onward, what this page lists stays
true for every 4.x release, until a 5.0.0 says otherwise in its own policy.

The design is [doc 143 §3](<143 - The Workspace and the Freeze.md>), and the rulings it
applies are the owner's of 2026-12-23 (Q22–Q24 and doc 143's open questions, recorded on
Industrial/voltaic#503).

## What is frozen, and for how long

**For all of 4.x:**

| Frozen | What that means | Not frozen |
|---|---|---|
| **syntax** | a file that parses under 4.y parses under every later 4.z, in the same edition | additions: a spelling that was an error before |
| **meaning** | a program that builds under 4.y builds under every later 4.z and does the same observable thing | **the bytes of the generated Rust**, which may change in any release |
| **diagnostic codes** | a `VLTnnnn` once shipped keeps its meaning and is never reassigned; a retired code stays listed as retired | message text, help text and notes; adding a code |
| **the interface file format** | major version **1** throughout 4.x; a minor version adds line kinds | adding a kind |
| **JSON documents** | `schema: 1`, `voltaic-sig/1`, `"skeleton": 1` keep the additive rule each already states | adding a field |

**What "meaning" includes.** Voltaic's inference writes its answers into the Rust, so an
inference improvement that makes a failing program build is an addition. One that changes
the judgement of an *unchanged* published definition changes its interface file: a widening
is allowed in a minor release, and **a narrowing for unchanged source is allowed only in a
new edition**. Without that rule, upgrading voltaic could make `voltaic semver` call an
untouched crate broken.

**The diagnostic codes frozen at 4.0.0** are every code `docs/STATUS.md` lists at the
release commit, including those allocated while 4.0 was being built. Spellings that change
before the 4.0.0 release commit are not frozen; the freeze starts at that commit.

## Editions

A later surface change is a **new edition**, shipped in a minor release with a
`voltaic migrate --edition` rewrite, not a major release. Every 4.x reads every edition 4.x
has shipped, so a file marked with an older edition, or with none, still builds after a
newer edition exists. `voltaic migrate --edition` arrives with the first real edition after
`4.0`; 4.0.0 has nothing for it to rewrite.

**Where the edition is written:**

1. a file-level attribute before the first item, `@!voltaic.edition "4.0"` (the same marker
   as `@!voltaic::edition "4.0"`);
2. the crate's `Cargo.toml`, as the default for every file of the crate:

   ```toml
   [package.metadata.voltaic]
   edition = "4.0"
   ```

3. **neither written means `4.0`, forever.** No 4.0 file ever needs a marker.

The file's marker wins over the crate's default, so a crate can cross to a new edition one
file at a time. A single-file program has no `Cargo.toml` and uses the marker.

**An edition is named after the release that introduced it.** `4.0` is the frozen surface,
and a later edition is the minor release that shipped it, such as `4.3`, so the name tells a
reader the oldest voltaic that reads the file. An edition this voltaic does not read is
`VLT0152`, as is a marker after the first item or a second marker.

**What an edition may change.** An edition differs from the one before it in exactly three
places, each registered on one page: the keyword table
(`crates/voltaic-lexer/vlt/edition.vlt.md`), a parser branch, and a lowering (both
`crates/voltaic-parser/vlt/edition.vlt.md`). `every_edition_difference_is_registered`
fails on a named edition anywhere else, which is what keeps the cost of reading every
edition bounded.

**tree-sitter and the highlighters** read the union of every edition's syntax, since a
grammar cannot dispatch on a marker it has not parsed yet. A word one edition reserves and
an older one allows is highlighted as a keyword in both.

**The test edition.** 4.0.0 ships one real edition, `4.0`. A second, `test`, exists so the
compiler's own tests exercise the dispatch before a real one needs it: it reserves `probe`,
which `4.0` allows as a name. It is read only when `VOLTAIC_TEST_EDITION=1` is set, and is
otherwise `VLT0152`, so no user can write it.

## Editions and seed generations

- **Editions are for user code.** A later edition is a minor release with a
  `voltaic migrate --edition` rewrite, gated like the 4.0 rewrites on identical generated
  Rust.
- **Seed generations are for the compiler's own source**, and no new generation is needed
  within 4.x. A compiler reads every edition, so adopting a new edition in the compiler's
  own source is an addition from the seed's point of view, carried by a seed refresh.
- **The compiler's source is written in the newest shipped edition only**, which
  `the_compiler_is_written_in_the_newest_edition` checks against every crate's manifest
  default and every file marker. Adopting a new edition in the compiler goes: ship the
  edition, refresh the seed so it reads it, migrate the crates with `--edition`, then bump
  the manifests, one pull request per crate.
