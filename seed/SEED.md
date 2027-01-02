# The bootstrap seeds

Plan 72 (`docs/66 - 72 - The Seed Compiler.md`) leaf 3, with a second generation
added by row 102 (`docs/100 - 102 - The Seed Across the Turn.md`) step 3 and a
third by the 4.0 turn (`docs/142 - 142 - The Turn to Voltaic 4.md`).

This directory holds the **only binary this repository tracks**. It is
`crates/voltaic-seed` compiled to `wasm32-wasip1`: `.vlt` in, `.rs` out, and
nothing else — no `check`, no `fmt`, no `watch`, no colour.

| | compiles | built by | why it exists |
|---|---|---|---|
| `voltaic-g4.wasm` | g4 | first the g2-written tree at T1 (doc 142 §5), since then the g4 tree as a chain | every crate in `seed/GENERATION`, all marked `g4` |

### `voltaic-g2.wasm` was here, and doc 142 §7 retired it

There were two for the duration of the 4.0 turn. `voltaic-g2.wasm` compiled
generation 2 (the 3.x surface), its first blob was built by the generation-1-written
front end in the tree, and it was refreshed from the g2 tree as a chain (#32 Q1)
until T1 froze it. Its last blob was **3,721,833 bytes**, sha256
`437ebebda5a4375d1a897de5647ae959a17901f4d9f21fd98c8a542572939a76`, blake3
`ed8e3f9de1fb805b838acc65c40ff30dcfd93b56f23110cdd62f89ba739739d9`, and its
`previous blob` was `06ae54ff76e2dd8e6c6d2084c23c21f9828c653ae704af392ba89b996c9f05db`.

It was retired under the same two conditions as g1 below, which doc 142 §7 carries
over from row 102 §3.1:

1. **`seed/GENERATION` holds no `g2` line.** Batches 7 and 8 took every crate
   to `g4`, one reviewable commit each (#504 wave 3).
2. **`fixpoint` green on g4 from two independent clean clones**, on the blob
   the batch 10 refusal produced (the #821 refresh, sha256
   `a1e77df918ec71e4408628f3f81e981509130257cc422c51880b4d15b4ed1338`): once
   before the deletion and once after it, two `git clone`s each time (#504's
   retirement PR records the runs).

The g4 table's `built by` no longer reads `g2`. It did while the g4 blob was the
one T1 cut from a tree written wholly in g2, which was the invariant's strict form;
every refresh since was built from the tree the previous g4 blob bootstrapped, so
the table now records that chain and keeps the T1 cut in its history, as g2's
table kept `g1` in its prose.

### `voltaic-g1.wasm` was here, and row 102 §3.1 retired it

There were two for the duration of the first turn. `voltaic-g1.wasm` compiled
generation 1, was built by the pre-Voltaic Rust implementation that plan 72 then
deleted, and was **1,005,170 bytes**.

Keeping it was deliberate and the reason is worth preserving, because it is the
reason the retirement had preconditions rather than being a tidy-up: retiring a
seed when it stops being *used* would mean a defect found in its successor leaves
nothing able to rebuild the repository — and that defect would be found on a
clean clone, where the generated trees are absent and there is nothing to fall
back to.

So §3.1 set two conditions, and both were met before the file was deleted:

1. **`seed/GENERATION` holds no `g1` line.** Row 103 leaf 6 took all fourteen
   crates across, one reviewable commit each.
2. **`fixpoint` green on g2 from a clean clone, twice.** Verified on the
   pre-migration tree (doc 100 §10.8) and again on the fully migrated tree — two
   independent `git clone`s each time, because two runs in one clone would be a
   cached pass and would not notice a non-deterministic blob.

What this buys is one megabyte of history that does not delta-compress, and one
fewer thing that can go stale. What it costs is the fallback above, which is why
the conditions are written down here rather than only in the plan.

## What it is for

`crates/voltaic-ast` and `crates/voltaic-fmt` are **written in Voltaic**. The Rust
under each one's `src/` is generated from the `.vlt` beside it. Something has
to break the resulting cycle, because `voltaic-cli` is built from `voltaic-fmt`,
which is built from `voltaic-ast` — so on a clean clone with those trees
untracked, nothing exists that could generate them.

This blob is that something. Every self-hosting language needs one; what
differs is the form. rustc downloads the previous beta, Go requires a previous
toolchain in a documented chain, OCaml commits bytecode, and Zig commits
`zig1.wasm` — which is the model this follows, including the part that matters
most: **the seed was built from the Rust implementation before that
implementation was replaced.** Zig's C++ compiler produced the first
`zig1.wasm` and was deleted afterwards. A seed built the other way round is
verified by a compiler the seed is supposed to underwrite.

`docs/64 - 70 - The Source Beside the Crate.md` §1 is the full survey.

## The invariant, which outlives every blob

`compiles` and `built by` are row 102 leaf 8, and they exist so that §1.2's
invariant is *checkable* rather than only stated:

> A generation's seed must be built by the previous generation's compiler, before
> the previous generation's source is replaced. Equivalently: at no point is the
> only compiler for a language written in that language.

A blob built by itself is exactly what that forbids, so
`crates/voltaic-seed/tests/blob.rs` asserts `built by` never names the generation
in `compiles`.

For the retired g1 it named no generation at all, which was the base case: the
compiler that produced it was the committed Rust one, and plan 72 deleted it
afterwards — the same shape, and the same order, as Zig's C++ compiler producing
the first `zig1.wasm`.

The retired `voltaic-g2.wasm` was first `compiles: g2` and `built by: g1`, because
doc 100 §1.3's ordering wrote generation 2's front end **in generation 1**. That is
the one ordering that satisfies the invariant, and the table was where a future
reader could check that it was followed rather than take it on trust.
`voltaic-g4.wasm` repeated it at T1: `compiles: g4`, `built by: g2`, cut from a tree
whose every crate was still written in g2. Both records stay in this file now that
the blobs that wrote them are gone, because they say how the current blob came to
be and not where a file is.

`crates/voltaic-seed/tests/blob.rs` recomputes the hash and fails if it does not
match this table, so a hand-edited blob and a stale row are the same failure.
It is updated by the test, not hand-edited:

```bash
VOLTAIC_UPDATE=1 cargo test -p voltaic-seed --test blob
```

The update rewrites this table and then **fails**, which is deliberate and is how
every other expectation in this repository behaves: a changed hash is a changed
compiler and has to be looked at rather than absorbed into a green build.

## The retired g2 blob's provenance

Kept as the record of the chain the g4 blob descends from. It is no longer an
identity table, so `blob.rs` does not look for its blob: the row that named the
generation is `compiled`, not `compiles`.

| | |
|---|---|
| built from commit | **refreshed** by batch 6 of the 4.0 work (#506, #688, #505 waves 2-3: the formatter that prints the 4.0 spellings and keeps the spelling it is given, and the migrator whose output is the formatter's and whose `borrow` keeps a `&` it cannot prove, which move the generated fmt, driver and cli; the previous blob (sha256 06ae54ff76e2dd8e6c6d2084c23c21f9828c653ae704af392ba89b996c9f05db) bootstrapped the merged tree and its build compiled, the tree regenerated by its own build built this blob, and `fixpoint` holds); before that by batch 5 of the 4.0 work (#511, #522, #523, #525, #524, #526, #528: the inner-scope `=` that assigns and the `reassign` rewrite, the 4.0 declaration spellings, `do h`, the `par` hint, the registered batch 5 rewrites, the rewrite-declared sidecar difference and VLT0148, which move the generated parser, AST, emit, lattice, driver, diag, lsp and cli; the previous blob (sha256 c297d16432d2488d497379f35cefcf581d297da1ee56f0def0826bc4df9ce2ac) bootstrapped the merged tree and its build compiled, the tree regenerated by its own build built this blob, and `fixpoint` holds); before that by batch 4 of the 4.0 work (#512, #514, #518, #519, #681 item 1, #680, #513, #520, #521: dotted paths, inferred borrows, `mut` and `move`, propagation values and unions, `async` and `const fn` inference and the module-scope value, which move the generated parser, driver, lattice, emit, diag, lsp and cli, and add `const` to `refine::narrowest` and `capability::type_end`; the previous blob (sha256 ce49ba4456973f3925fa14b877ed1c8555ee0692c41b03ca444dc8c0cc0decf3) still carries #680's bug, so it reads `voltaic-cli`'s `migrate_command` call to `migrate_text` as fallible once the `~` workaround is gone: the merged tree was bootstrapped by the previous blob with that `~` restored, regenerated by its own build without it, and that build built an intermediate blob (sha256 e8a7ac3cb6b130c3843a9bb025dace339fa250c8a6623ec56533d50c0bd99aa9), and after the integrator's `propagate`, `const` and line-cap fixes a second (sha256 aa7e092d01752282a38fef40dda102bba0813638626348d2b243bfdea54b9b49); after `dotted`'s `joined` (the `inferred` gate) the tree regenerated by its own build built this blob, which bootstraps the tree to byte-identical Rust; `fixpoint` holds); before that by batch 3's dry-run fixes (#510, #509: `settle_members` runs `macro_names`, and the token rewrites repeat to a fixpoint, which move the generated `voltaic-driver`; the previous blob (sha256 dd9aeefff93375c63269b3ad86331ff4aca8bcb09cf8c93b69f1f6d2aebf2fd6) bootstrapped the tree, the tree regenerated by its own build built this blob, and `fixpoint` holds); before that by batch 3 of the 4.0 work (#510, #509, #506, #507, #515, #508: the token batch, whose both-spellings parser, macro table, unit-tail typing and record construction move the generated lexer, parser, driver, emit, lattice and diag; the previous blob (sha256 592ca81a6413cb331fe84036ae48ba25d29d583e9fad47f2309d509a855c78c0) bootstrapped the merged tree, the tree regenerated by its own build built this blob, and `fixpoint` holds); before that by batch 2 of the 4.0 work (#505, #623, #516: the migrator framework, member schemes and the default std import, VLT0302 and the registered `shadow_rename`, which move the generated `voltaic-driver`, `voltaic-lattice` and `voltaic-cli`; the previous blob (sha256 28dc16aacd962ecc3cd3e4a868693ee02970d0fff924d945f951d025068b13d6) bootstrapped the merged tree, the tree regenerated by its own build built this blob, and `fixpoint` holds); before that by batch 3 of the 3.0 work (#587, #497, #584, #585, #578, #579, #581, #582, #586, #593, #594, #596, #601, #602, #597, #50, #45, #56, #43, #467, #549, #54, #53, #58, #149, #57: the previous blob (sha256 295e288c9837a5d7aa79eeec2ed0b36c4dafd1c01dd291c54d80288bd255d423) reads `Some text.clone ()` as `Some(text.clone, ())`, which breaks `voltaic-parser`, so the tree was bootstrapped by the previous blob with that one generated line corrected by hand, regenerated by the compiler it built, and that compiler built this blob (sha256 94fb60f77e20fa5f21a0b6822ff967f667b0bcd10083d96d0e0f382c3b46904f): the fixpoint); before that by batch 2 of the 3.0 work (#43, #54, #56, #57, #58, #149 and the follow-ups: the previous blob (sha256 517a6fdc7be8309d3a9500cfbb0e1969ddfc8b83147c43b18971331b7506ce9f) mis-folds `f a $ b` for an imported or qualified callee, so a clean-clone bootstrap did not build `voltaic-driver`; the merged tree was generated by a compiler built from the follow-ups branch, whose binary then regenerated it byte-identically and built this blob (sha256 295e288c9837a5d7aa79eeec2ed0b36c4dafd1c01dd291c54d80288bd255d423): the fixpoint); before that by Industrial/voltaic#145 (binary patterns, `<<version:4, ihl:4, rest @ ..>>`, so `examples/binary_pattern.vlt.md` transpiles under the blob; the tree's own `.vlt` writes none, so the previous blob (sha256 99ec6256251bd2ffcf4ae8291ac05557d23d2512a7e3bc12f907798ad5fd49f9) bootstrapped the tree directly, the tree built this blob, and the blob built from the tree it bootstrapped is byte-identical: the fixpoint); before that by Industrial/voltaic#120 (a record pattern in a binding may be laid out one field per line; that refresh changed the size and hash rows below but not this one, so the previous blob row it left was #320's); before that by Industrial/voltaic#320 (slice 7: `self` is no longer a keyword and is refused as VLT0118, and `solver.vlt` drops the `.as_mut ()` workaround #456 added, since the blob carries #454's `&mut it.field` fix; the tree's own `.vlt` never spells `self` and the previous blob (sha256 e1323aa0e9c9a02d2b7dbd3d2eae453ca19c59d6faeb813042795bc52e76cc4b) already carries #454, so it bootstrapped the tree directly, the tree built this blob, and the blob built from the tree it bootstrapped is byte-identical: the fixpoint); before that by Industrial/voltaic#122 (`voltaic fmt` prints the last of several arguments to a function the file declares with `$`, and the driver folds `f a $ x` back into one call before any pass reads it, so the reformatted compiler `.vlt` propagates `?` onto the whole call; the previous blob (sha256 36cd6c546cfe8f431e742257d1134479c451f0e71fd7a5f435f6a37ddd214428) lacks that fold and mis-propagates the reformatted tree, so the tree it was built from is the tree before the reformat plus the fold, and the reformatted tree this blob bootstraps regenerates byte-identical Rust: the fixpoint); before that by Industrial/voltaic#320 (PR 2k: signatures everywhere spell the receiver as its type (`Self`, `&Self`, `&mut Self`) and the examples are respelled; the previous blob (sha256 ef286d0852bb5267c2ecbddfe68f5d44af79635e1eaac7287f5e6bc8cde68a13) does not know that spelling in every signature; a chain of one intermediate blob: the previous blob bootstrapped the tree, which built this blob (sha256 53ed14c4607c7202258d9291a526bcb96f95772f3dcc384d5deca6d9e8863ba9), and the blob built from the tree it bootstrapped is byte-identical: the fixpoint); before that by Industrial/voltaic#320 (PR 2j: class declarations accept `Self`, `&Self` and `&mut Self` receivers and the examples are respelled; the previous blob (sha256 f90d2049a5070b29bdb29c62799deaa17b0efdb40e6d5ea81e1de226c655e369) does not know the new spelling; a chain of one intermediate blob: the previous blob bootstrapped the tree, which built an intermediate blob (sha256 ef286d0852bb5267c2ecbddfe68f5d44af79635e1eaac7287f5e6bc8cde68a13), and the blob built from the tree it bootstrapped is byte-identical, twice: the fixpoint); before that by Industrial/voltaic#320 (PR 2i: `voltaic migrate --receivers` and the corpus respell, so examples/ spells member signatures without `&self`; the previous blob (sha256 a8930cd3b4be0490b3388e94ff38d97ddaf7dcb80148b38f574b11433e0adbc3) does not know receiver-less signatures (VLT0103 arity on `examples/class.vlt.md`); a chain of one intermediate blob: the previous blob bootstrapped the tree, which built this blob (sha256 f90d2049a5070b29bdb29c62799deaa17b0efdb40e6d5ea81e1de226c655e369), and the blob built from the tree it bootstrapped is byte-identical, twice: the fixpoint); before that by Industrial/voltaic#320 (PR 2h: the corpus migration, so examples/ nests its class members; the committed blob predates the parser that reads them in class blocks; a chain of one intermediate blob: the previous blob bootstrapped the tree, which built this blob (sha256 a8930cd3b4be0490b3388e94ff38d97ddaf7dcb80148b38f574b11433e0adbc3), and the blob built from the tree it bootstrapped is byte-identical: the fixpoint); before that by Industrial/voltaic#320 (PR 2e: members under a data inherit its lifetimes and type parameters, so the parser lowers `(self Parser<'a>)` receivers; a chain: the previous blob bootstrapped the tree, which built an intermediate blob that bootstrapped the tree again, and the blob built from that is byte-identical to it (sha256 919cfd0328009c710713dec3ff8ba674a8f66ef46835828671cbb57120596dd8), also after `voltaic migrate --members` moved row.vlt's equations); before that by Industrial/voltaic#320 (PR 2d: voltaic migrate --members moved the compiler own struct receiver equations under their data; a chain: the previous blob bootstrapped the unmigrated tree, which built an intermediate blob (sha256 da4f8742b9c2216fda81f6a4214836331b60e92956b6c2359896fb5cbd5c091c); that blob bootstrapped the migrated tree and built the committed blob, and a third build is byte-identical); before that by Industrial/voltaic#320 (PR 2c: the parser reads members under a sum type and the compiler own .vlt is migrated by voltaic migrate --members; the previous blob bootstrapped the tree, which built an intermediate blob (sha256 472496bd5384c1bc3badc0853bd43515a836e1b57adf24de96130c8db72fb7fc) that bootstrapped the migrated tree, and the blob built from that is byte-identical to a third build: the fixpoint); before that by Industrial/voltaic#312 (the formatter rewrites a pattern-only guard ladder into equations, so the tree own .vlt changes; the previous blob bootstrapped the tree, built an intermediate blob (sha256 cae68015988c096f3b40216580d78d3cf731a531a650e19c95e9438f04590495) that bootstrapped it again, and the blob built from that is byte-identical to it: the fixpoint); before that by Industrial/voltaic#332 (PR 2g: cross-file methods and crate-qualified calls in the propagation finder; before it PR 2f: `propagate` attaches `(self T)` functions before it walks, so receiver methods are `~` sites and parser.vlt, lexer, source, scope and specialise lose their `?`; a chain through one intermediate blob, below); before that by Industrial/voltaic#332 (PR 2e: the finder treats a chain-final Result/Option call (`.map_err`, `.ok_or`, `.ok`, `std::fs::*`) as fallible and walks receiver-equation members, and the migrator drops their `?`; a chain through one intermediate blob, below); before that by Industrial/voltaic#332 (PR 2d: the compiler's own `.vlt` is migrated by `voltaic migrate --propagate`, so a call that can fail carries `~` or nothing and 334 explicit `?` are gone; the previous blob cannot parse the migrated tree, a chain through one intermediate blob, below); before that by Industrial/voltaic#350 (PR 3a: the blob contains the import resolver, `voltaic migrate --imports`; the tree still parses `import`, so the previous blob built it; a chain through two intermediate blobs, below); before that by Industrial/voltaic#348 (wave 6a: `export` becomes `pub` and `export` is refused with VLT0118, a chain through two intermediate blobs, below); before that by Industrial/voltaic#289 (7b: `|>` is deleted and the parser refuses it with VLT0118; the compiler's own `.vlt` never spells it, so the previous blob bootstrapped the tree directly and one build is the whole chain); before that by Industrial/voltaic#289 (6b: the `else` operator replaces `catch` and `??`, which are deleted; the previous blob cannot parse `else`, and the tree's own `.vlt` does not use it, so one build is the whole chain, below); before that by Industrial/voltaic#32 (plan 99 wave 2: a loop over a cursor folds into a `for`, and `for` is deleted, a chain through an intermediate blob, below); before that by Industrial/voltaic#32 (plan 99 wave 2: rows on one scrutinee fold into a `match`, and `case`/`of` are deleted, a chain through an intermediate blob, below); before that by Industrial/voltaic#32 (plan 99 wave 2: a ladder at statement position, and `if` is deleted, a chain through an intermediate blob); before that by Industrial/voltaic#86 (plan 105 milestone 2: the specialised-class surface, so `examples/` may use it); before that by Industrial/voltaic#191 (plan 99 wave 2: the emitter folds a `loop` that opens with an exit into `while`, and `while` is deleted); before that by Industrial/voltaic#33 (plan 100 leaf 6: the emitter consumes `#[voltaic::opaque]`, so `examples/attributes.vlt.md` emits differently); before that by row 103 leaf 6's first commit; originally row 102 step 3 |
| compiled | g2 |
| built by | the g2 tree at the commit that carried this blob, bootstrapped by the previous blob below (a refresh, #32 Q1) |
| previous blob | `06ae54ff76e2dd8e6c6d2084c23c21f9828c653ae704af392ba89b996c9f05db` |
| size | 3721833 bytes |
| blake3 | `ed8e3f9de1fb805b838acc65c40ff30dcfd93b56f23110cdd62f89ba739739d9` |

This is the invariant's **ordinary** case, where g1's was the base case. The
compiler in the tree reads generation 2 — doc 87 §5.6's `else` tail and §5.7's
ladder expression are the last two pieces, added by row 99 wave 2 — and is itself
written in generation 1. So it can produce generation 2's seed *before* generation
1's source is replaced, which is the ordering the invariant is about.

`blob.rs` asserts the pair: a blob whose `built by` names its own generation is
refused **unless** the table also records the `previous blob` it was bootstrapped
from, which is the refresh rule below.

It is **109,331 bytes larger** than `voltaic-g1.wasm`, which is the surface
additions and their tree-sitter-free plumbing rather than anything surprising;
both blobs are the same crate at different commits.

### Why it was refreshed once, before the migration rather than during it

The version-skew rule below says to refresh when the seed can no longer parse
this repository's own `.vlt`. That trigger had not fired yet when this refresh
was done — **and doing it early was the point**, because of §1.2's invariant:

> A generation's seed must be built by the previous generation's compiler, before
> the previous generation's source is replaced.

g2's `built by` is *"the generation-1-written front end in the tree"*. That
description is true exactly while every crate's `.vlt` is still generation 1.
Row 103 leaf 6 migrates them one at a time, so from its first commit onward the
tree is mixed and then generation 2 — and a g2 blob rebuilt from a generation-2
tree is `built by: g2`, which `blob.rs` refuses and §1.2 forbids.

So the window for refreshing g2 is **before the migration starts, and only
then**, and it closes for good. The refresh picked up row 99's zero-argument
chain fix — `postfix` declining every postfix on a unit literal, and
`application` continuing its own postfix chain — which a migrated `.vlt` needs
the blob to understand, since a migrated chain is spelled `self.cur.peek
().expect "…"`. Without it `the_g2_blob_and_the_tree_agree_on_every_ported_crate`
would go red on the first migrated crate and the blob could not legitimately be
rebuilt to fix it.

Two things were checked rather than assumed, both because `AGENTS.md` records
that the refresh task's stdout is cached and can report a previous run's number:
the blob changed, by `stat` and `git status seed/` (1114592 → 1114501 bytes); and
it is **deterministic**, by building it twice and comparing sha256 — identical.

**If the seed must be refreshed again during the migration, that is a problem to
stop and think about, not a command to run.** It would mean generation 2's seed
being built by generation 2, which is the one ordering this directory exists to
prevent.

### Corrected 2026-12-07: a refresh from the g2 tree is legal, as a chain

The paragraph above was overtaken twice. In practice, main refreshed the g2 blob
from the generation-2 tree at least five times after the migration (bcd931c,
70f0764, 5626044, fbb2a50, eeebc77), while this table went on saying `built by:
g1`. Then the owner settled it on Industrial/voltaic#32 Q1. **Refreshing
`voltaic-g2.wasm` from the g2 tree is legal** when the previous blob builds the
tree that builds the new blob, and `fixpoint` is green on a clean clone.

That keeps §1.2's property, *at no point is the only compiler for a language
written in that language*, in the form that matters. Every blob is reachable from
its predecessor by a build that predecessor can run, back to the g1-built blob
and the deleted Rust compiler before it. The table records the link, so the
`previous blob` row is required whenever `built by` names the blob's own
generation. Plan 99's #191 is the first refresh recorded this way: it added the
`while` fold to the emitter and deleted `while`. The blob built from that tree
regenerates every crate from the migrated source byte-identically to its output
from the unmigrated source (doc 97 §10.52).

When the emitter changes, a refresh takes two builds. The previous blob
bootstraps the tree, which builds an intermediate blob that already carries
the change. That blob bootstraps the tree again, and the blob built from that
tree is the one committed. A third build from the tree it bootstraps produces
the same bytes, and that is the fixpoint. `previous blob` names the blob the
chain started from.

When the tree's own source needs a spelling the previous blob cannot parse, the
chain gains a link, and #32's deletion of `if` was the first. The previous blob
bootstrapped the tree with only the parser's addition (statement-position
ladders, still written with `if`; #32's first commit applied to main), and that
tree built an intermediate blob (sha256 `b46d9cad71061d72d85bd9b0a7f3d5d89399e1ea5913a1f4445e3394aec8269d`). The intermediate blob
bootstrapped the migrated tree, which built the committed blob, and that blob
rebuilt itself byte for byte. The committed blob regenerates every crate
identically to the intermediate blob's output from the unmigrated tree, apart
from blank lines (doc 97 §10.53).

#32's deletion of `case`/`of` was the second. The previous blob bootstrapped the
tree with only the parser's fold (rows on one scrutinee become a `match`, still
written with `case`; #32's first commit applied to main), which built an
intermediate blob (sha256 `900ee715a8af545b801b1bd1a3d136aecfb1a2d050aa70eed491de490c359f04`). That blob bootstrapped the migrated tree,
which built the committed blob, and that blob rebuilt itself byte for byte. The
committed blob regenerates every crate identically to the intermediate blob's
output from the unmigrated tree, apart from blank lines and one `_ => ()` arm
(doc 97 §10.54).

#32's deletion of `for` was the third. The previous blob bootstrapped the tree
with only the parser's fold (a loop over a cursor becomes a `for`, still written
with `for`; #32's first commit applied to main), which built an intermediate blob
(sha256 `0e7d8bda02bc4b2d823afd61c02d9808d7eed263a4bc2aeefb602275412058b5`). That blob bootstrapped the migrated tree, which built the
committed blob, and that blob rebuilt itself byte for byte. Both regenerate every
crate from the migrated tree byte for byte as the intermediate blob did from the
unmigrated tree (doc 97 §10.55).

#289's deletion of `catch` and `??` was the fourth. The compiler's own `.vlt` uses neither spelling nor `else`, so the previous blob bootstrapped the migrated tree directly, and the blob built from it (sha256 `95c6bf4b0bb5c7e0fb6db6d2a4c15252f519714c64abd8fce60c757a9d0d77a8`) is the committed one. It parses `else`, which the previous blob cannot, and it rebuilt itself twice byte for byte (the fixpoint). That is why `across_the_turn` runs the `coalesce` and `fallible` examples.

#289's deletion of `|>` (slice 7b) was the fifth. The compiler's own `.vlt` spells it only inside string literals, so the previous blob (sha256 `95c6bf4b0bb5c7e0fb6db6d2a4c15252f519714c64abd8fce60c757a9d0d77a8`) bootstrapped the migrated tree directly, and the blob built from it (sha256 `1e682e029a12b053acbab461a1b6c2ed8dcb158154dc54ad9fe63022448ca72a`) is the committed one. It refuses `|>` with VLT0118, which the previous blob parses as an operator. `across_the_turn` is green with no skips.

#289's rename of `export` to `pub` (wave 6a, #348) was the sixth, and a chain. The previous blob (sha256 `1e682e029a12b053acbab461a1b6c2ed8dcb158154dc54ad9fe63022448ca72a`) cannot parse `pub`. The lexer first accepted `pub` beside `export` and the formatter's `split_visibility` took both (still spelled `export`), and the previous blob built that tree into an intermediate blob (sha256 `23e61f979741008a316a30957aa6de52871fceccb4764ea00dd71b6a7ad50ce0`). That blob bootstrapped the tree respelled by `.tmp/voltaic2/348/respell.py` (2,000-odd `.vlt` lines, generated Rust byte-identical: `generated_snapshot`, `examples` and `port` ran green under `VOLTAIC_UPDATE=1` with no diff), which built a second intermediate blob (`5d790b5c2b2dd8de445f71875952655f365a0c01ffc3092df8bf46ac4c199a8f`) that rebuilt itself byte for byte. The final tree refuses `export` with VLT0118 and `voltaic migrate` respells it; the second intermediate blob bootstrapped it, and the committed blob rebuilt itself twice byte for byte (the fixpoint).

#350's import resolver (PR 3a) was the seventh, and a chain of three links. The previous blob (sha256 `92254d5c8a898d6a23f8774f4de480c16619a00166e30849b2714f820c650350`) bootstrapped the current tree, which still parses `import`, and built an intermediate blob (sha256 `7151e873837f1dde642e8ac4b4ccf569441028bcdaecc9371addddfc3f39804b`) that contains the resolver and rebuilt itself byte for byte. That blob ran `voltaic migrate --imports` over `crates/*/vlt`, `examples` and `tests/golden` (generated Rust identical ignoring `use` order: `generated_snapshot`, `port`, `examples` and `across_the_turn` green, no skips; the two goldens that moved, `module.vrs` and `operator.vrs`, differ in `use` order only) and bootstrapped the migrated tree into a second intermediate blob (sha256 `923add96143e52859aad62af416546da8a1c95e82e37baedd1fa5e10b3e4fd2f`). The resolver emits one `use` statement per resolved name, which pushed the generated `voltaic-lattice/src/generate.rs` and `voltaic-parser/src/parser.rs` past the 1,500-line cap, so those two files keep their imports; the second intermediate blob bootstrapped that final tree into the committed blob (sha256 `e407c3df1d787dea1de1a76d4529fd4143a178f42e50993faeaf8f3a2abc0035`), which rebuilt itself twice byte for byte (the fixpoint).

Consequence for the plans: an addition the seed cannot parse no longer needs a
generation 3 (doc 97 wave 9's dated correction).

#332's implicit propagation (PR 2d) was the eighth, and a chain of one intermediate blob. The previous blob (sha256 `e407c3df1d787dea1de1a76d4529fd4143a178f42e50993faeaf8f3a2abc0035`) predates `#![voltaic::propagate]`, and the migrated tree has no `?` where propagation applies, so it cannot compile that tree. It bootstrapped the unmigrated tree (with the finder fix that holds the receiver of an `Option`/`Result` combinator such as `.unwrap_or` or `.is_some_and` out of propagation) into an intermediate blob (sha256 `c6dd2c57f81aaada8a8e4849efd73388b9e33ff6426dca8e3b22ba082145f40e`) that understands propagation. That blob bootstrapped the tree after `voltaic migrate --propagate` over `crates/*/vlt` and `examples` (generated Rust byte-identical: `generated_snapshot`, `port`, `examples` and `golden` unchanged) and the blob built from it has the same hash, so the intermediate blob is the committed blob and it rebuilt itself byte for byte (the fixpoint). Built with a stable 1.97.1 rustc and `wasm-opt -Oz --enable-bulk-memory`.

#332 PR 2e was the ninth, a chain of one intermediate blob. The previous blob (sha256 `c6dd2c57f81aaada8a8e4849efd73388b9e33ff6426dca8e3b22ba082145f40e`) lacks the chain-final finder, so it cannot compile the tree after `voltaic migrate --propagate` dropped `?` on `.map_err`, `.ok_or`, `.ok` and `std::fs::*` chains. It bootstrapped the unmigrated tree plus the finder change into an intermediate blob (sha256 `cc73f06792c2401ddaaaf7e63f1d1091e88ad91b875849b5be6505968472d569`). That blob bootstrapped the migrated tree (generated Rust identical: `generated_snapshot`, `port`, `examples`, `run` green) and the blob built from it has the same hash, so the intermediate blob is the committed blob (the fixpoint). Built with a stable 1.97.1 rustc and `wasm-opt -Oz --enable-bulk-memory`.

#332 PR 2f was the tenth, a chain of one intermediate blob. The previous blob (sha256 `cc73f06792c2401ddaaaf7e63f1d1091e88ad91b875849b5be6505968472d569`) does not see `(self T)` methods as `~` sites, so it emits different Rust for the tree after `voltaic migrate --propagate` dropped their `?` (`Ok(x.expect(..)?)` in parser.rs). The `voltaic` built from the unmigrated tree plus the finder change generated every crate's `src/` from the migrated `.vlt` (`voltaic gen`, because the previous blob cannot be the generator here), and that tree built an intermediate blob (sha256 `8260027b74db4930d6fa2d08d9aac85359fa4b72c430ecd98d8b74a2de5ed750`). That blob bootstrapped the migrated tree and the blob built from it has the same hash, so the intermediate blob is the committed blob (the fixpoint). Built with a stable 1.97.1 rustc and `wasm-opt -Oz --enable-bulk-memory`.

#332 PR 2g was the eleventh, a chain of one intermediate blob (A). The previous blob (sha256 `8260027b74db4930d6fa2d08d9aac85359fa4b72c430ecd98d8b74a2de5ed750`) cannot resolve cross-file methods or crate-qualified calls as `~` sites, so `voltaic migrate --propagate` over the corpus dropped 144 more explicit `?` and the previous blob emits different Rust for that tree (discharge.rs, resolve.rs). The `voltaic` built from the unmigrated tree plus the finder change generated every crate src/ from the migrated .vlt (`voltaic gen`), and that tree built blob A (sha256 `eee8b82b900ecc9b2a301e1cb8896014f7b5be7e83ab71e1e2028736b7973f34`). A bootstrapped the migrated tree and the blob built from it (B) is identical, so A is the committed blob (the fixpoint). Built with a stable 1.97.1 rustc and `wasm-opt -Oz --enable-bulk-memory`.

## Identity — g4

| | |
|---|---|
| built from commit | **refreshed** on main after #843 and #845 (2027-01-02, off `d18b4be5`): #843 changed `examples/class` and `examples/const_eval` (an inferred `const`, the `SIDES` split) and #845 culled `return`, neither refreshing the seed, so the previous blob's Rust for those examples disagreed with the tree's and `across_the_turn` failed; the tree at `d18b4be5`, bootstrapped by the previous blob below, built this blob (sha256 `f99a2fd6f73cb70878c12dda90783c74719b54f56c01b9cc88c477eee2253272`), it bootstraps that tree hermetically, and the tree it bootstrapped builds the same bytes. Before that, refreshed by the Voltaic 4 crossing of #513, #518 and #523 (2027-01-01): the crossed `voltaic-diag` writes `Error Reportable` and top-level class blocks for types it declares, which the previous blob refused as `VLT0148` (lifted by #839), and the crossed crates drop `mut` only #841's inference puts back; the pre-crossing tree built this blob (sha256 `d8cee33b5487452233b0bb3d8f195ed4384e1d6b476517331566b01caaa90b27`), it bootstraps the crossed tree hermetically, and the tree it bootstrapped builds the same bytes. Before that, refreshed on main by #821 (`d803009c`, 2026-12-31), the g4 chain refresh after batch 10's refusal of the retired 3.x spellings (#813) and the merge train behind it (#807): the tree whose every crate is marked `g4`, bootstrapped by the previous blob below, built this blob (sha256 `a1e77df918ec71e4408628f3f81e981509130257cc422c51880b4d15b4ed1338`), and `fixpoint` holds on it from two clean clones (#504). This is the blob doc 142 §7 says the retirement verifies. Before it, refreshed from the crossing and post-crossing trees by #695's successors (`fe7735d4`, `a60df6e6`, `b6f42464`, `af0350d4`, `2bf52bc7`); the first refresh was `v4/integrate-1`'s `fix: integration` commit (2026-12-29), because #745's parser reads a labelled construction as ending at `and` and its `record` rewrite writes that spelling, which the previous blob refused in the migrated `examples/borrows.vlt.md`. **Originally cut at T1** of the 4.0 turn (doc 142 §5.2), on `v4/t1` off `v4/g1-order` (`8c55cb28`): the tree as batch 6 left it, with every crate written in g2, `GENERATIONS` at `["g2", "g4"]` and `ACCEPTS` still `"g2"`, so that first blob was `built by: g2`. Built twice, from an emptied `target/wasm32-wasip1/release`, with the same sha256 (`a18bdae894e0de8d2f0377f99f0fe584ae5c44112fe3aa5fd202a3b0386873e0`) |
| compiles | g4 |
| built by | g4: the g4 tree at the commit that carries this blob, bootstrapped by the previous blob below (a refresh, #32 Q1); the chain starts at the T1 blob, which the g2-written tree built |
| previous blob | `d8cee33b5487452233b0bb3d8f195ed4384e1d6b476517331566b01caaa90b27` |
| size | 3915600 bytes |
| blake3 | `2acdab30acb9cbc212d5c88e964310774797f65c15983d999eec640480a02d6b` |

At T1 this was doc 100 §1.2's invariant in its **strict** form, as g2's own first
table was: the compiler in the tree read the 4.0 spelling beside the 3.x one, and
every crate's source was still written in g2, so the g4 seed was produced *before*
any g2 source was replaced. Every blob since is a refresh within the generation,
legal as a chain under #32 Q1, so the table now names the `previous blob` and
`blob.rs` requires it to.

**No `g3` blob ever existed.** The generation after g2 was named `g4` to match
Voltaic 4.0 (doc 142 Q1), so `seed-refresh-g4` is the task this file used to
call `seed-refresh-g3`.

From T1 until g2 retired the **g2 blob was frozen** (doc 142 §5.3): a g2 blob
rebuilt from a tree with `g4` crates in it could not have bootstrapped that tree by
itself. It retired with #504, and the g4 blob is now the only one.

## The toolchain input the bootstrap does not read (doc 138 R6)

`bootstrap.sh` runs the blob under `wasmtime` and then rustfmt, and nothing else, so a
clean clone bootstraps from the blob alone. What does depend on a toolchain is what the
built compiler writes: `voltaic sig --import` imports the standard library by default
(#623, doc 112 §14.3), Lattice types more of a file once it has, and the committed
`.vlt.sig` sidecars, the goldens and `tests/snapshots/generated_rust.txt` are generated with
it in the cache. The compiler's own generated Rust is byte-identical with and without it
(`port`), which is why the bootstrap is not affected.

Owner ruling R6 (2026-12-24) makes that input a pinned one, recorded here, and has CI
install it:

| | |
|---|---|
| nightly | `nightly-2026-08-08`: `rustc 1.99.0-nightly (1a98b1e13 2026-08-07)` |
| component | `rust-docs-json`, read from `share/doc/rust/json/{core,alloc,std}.json` |
| rustdoc JSON format | 61 (`RUSTDOC_FORMAT` in `voltaic-driver`, `rustdoc-types` in `voltaic-cli`) |
| cached as | `target/voltaic/sigs/std-1.99.0-nightly-1a98b1e13-61.vlt.sig`, 48,721 lines |
| pinned by | `devenv.nix` (`VOLTAIC_RUSTDOC_TOOLCHAIN`), and the `rust-docs-json` steps of `.github/workflows/ci.yml` and `publish.yml`, which run `voltaic sig --import --std` before the gates |

The three move together: a new nightly is a new format, a new `rustdoc-types` and a new
std file, and every committed sidecar is regenerated against it in the same commit.

## How to rebuild it

```bash
moon run :seed-refresh-g4   # seed/voltaic-g4.wasm
```

which is exactly:

```bash
cargo build --release -p voltaic-seed --target wasm32-wasip1
wasm-opt -Oz --enable-bulk-memory \
  -o seed/voltaic-g4.wasm \
  target/wasm32-wasip1/release/voltaic-seed.wasm
```

There was a `seed-refresh` beside it, which built g1, and a `seed-refresh-g2`,
which built g2; each went with its blob. **The remaining task keeps its `-g4`
suffix rather than taking the shorter name**, for the reason there were two in the
first place: what a generation's task builds is not the same thing as another's,
and one task with an argument would make refreshing the wrong one a typo away.
Refreshing g1 from a generation-2 tree was precisely the invariant violation
`blob.rs` exists to catch, and it would have caught it only *after* the bytes were
replaced. A next generation adds its own task (there was never a `g3`; see
*Identity — g4*).

`wasm-opt` is not optional and not cosmetic: the release build is 1,351,423
bytes and `-Oz` takes it to 913,549, so a blob built without it is a third
larger for no reason. `devenv.nix` pins both `binaryen` (for `wasm-opt`) and
`wasmtime` (to run the result).

## When to rebuild it

**Whenever the seed can no longer parse this repository's own `.vlt`.** That is
the version-skew rule, and `AGENTS.md` carries it:

> A surface row that the seed cannot parse must refresh the seed in the same
> commit.

rustc answers the same problem with `cfg(bootstrap)` double implementations and
Go with a version chain bumped about once a year. Both are expensive because
their seeds are *releases*. This one is a build artifact, so the answer is one
command and one re-committed file — and that is only cheap while the seed is
unreleased, which is also the window in which Voltaic's surface still moves.

Refreshing it for any other reason is churn: a new blob is ~900 KB of history
that does not delta-compress, so the rule is a trigger and not a cadence.

## Running it

```bash
wasmtime run --dir . seed/voltaic-g4.wasm crates/voltaic-ast/vlt <out-dir>
```

`--dir .` is required — WASI grants no filesystem access by default, so without
a preopened directory the seed cannot read a single `.vlt`.

The output is **not** what is committed until rustfmt has run on it. Voltaic
targets rustfmt's defaults and this repository sets `tab_spaces = 2`, so the
pipeline is seed, then the native rustfmt with the repo's config. `bootstrap.sh`
does both.

#315 moved the interpolation marker from `#{expr:spec}` to `{expr | spec}`, with `{{` and `}}` as the escapes: a chain of two links. The previous blob (sha256 `cae68015988c096f3b40216580d78d3cf731a531a650e19c95e9438f04590495`) cannot read the new spelling, so it bootstrapped a tree carrying only the lexer and parser change in the old spelling, which built an intermediate blob B1 (sha256 `2f0bf21d4a084a12d01c0c7f9317ebf71e74d7d10cfd264d602ae72b4ed047c4`, 1,874,184 bytes, blake3 `1429a335035a4c09c7cd0eb0242d46067f0825715fd19dbffd692b1f11c686ad`). B1 bootstrapped the migrated tree and rebuilt itself byte for byte. The `errors` message holes (`{0}`) and the formatter then changed, so B1 bootstrapped the final tree into the committed blob (sha256 `758559b878c933c431e5117fb943498b2c4ce98fd1424e946371887e665c8d7e`, 1,874,305 bytes, blake3 `025067341dc488c6b256832dcacdb439ae638ca9643715c906229ac235939c02`), which rebuilt itself twice byte for byte (the fixpoint).

#317 (the formatter rewrites `x := x op v` to `x op= v`, and the emitter fix of #388 reaches the blob) was a chain of one intermediate blob. The previous blob (sha256 `758559b878c933c431e5117fb943498b2c4ce98fd1424e946371887e665c8d7e`) bootstrapped the tree, which built an intermediate blob (sha256 `93c2ed6dcd808d227866f6dcf88f1bb5e52f62e556f4be4c4f1e46cb8f2056a5`, 1,881,035 bytes, blake3 `3b478f60d845b873e806b0aa274df1ee89993b51e88d726d7cf8266e250d1548`). That blob bootstrapped the tree again (the driver tests in `legacy.vlt` lose their #386 variable-binding workarounds, which only a blob carrying #388 emits correctly) and the blob built from that is byte-identical to it, as is the one after: the fixpoint. The committed blob is the intermediate one.

#318 (the `@` attribute spelling, lexer and parser, with the whole corpus respelled) was a chain of two links. The previous blob (sha256 `11b7fa974bc0252d39baedf4e24c2fac3d27d7db70a18fa886b663d61abda891`) cannot lex `@`, so it bootstrapped the tree at the lexer commit (old corpus spelling), which built an intermediate blob A (sha256 `9d0fd2c2f65f29994b9098248ec72aa9811179d65642e11f34cb05d71ee8c13b`). A reads `@` on items but not on data fields, so it regenerated only the crates the seed needs from the respelled tree, which built the committed blob (sha256 `50db5e120915b7ed861574084912f25aa2cb40f1728b007d9331d1596b23c7aa`, 1,887,702 bytes). That blob bootstrapped the whole tree and the blob built from that is byte-identical to it, as is the one after: the fixpoint.

#319 (brace-free `data`: one field per line, `@derive` for the derive list, with the whole corpus respelled) was a chain of one intermediate blob. The previous blob (sha256 `50db5e120915b7ed861574084912f25aa2cb40f1728b007d9331d1596b23c7aa`) cannot read a field block, so it bootstrapped the tree at the parser commit (old corpus spelling), which built the committed blob (sha256 `24da16b6e643d5f3850e5ff864bdb63858b8f026349db65bab2f21ffbea8b7bb`, 1,893,393 bytes). That blob bootstrapped the respelled tree, whose generated Rust is byte-identical to the old spelling's, and the blob built from that is byte-identical to it: the fixpoint.

#320 (`it` in instance blocks, #431, with examples respelled) was a chain of one intermediate blob. The previous blob (sha256 `53ed14c4607c7202258d9291a526bcb96f95772f3dcc384d5deca6d9e8863ba9`) bootstrapped the tree at main c9c215e5, whose generated Rust built the committed blob (sha256 `7bd923043dbaa7aae6157ce0813363acc13ee7c4e364a28fa7905107c3f3e66f`, 1,943,391 bytes). That blob bootstrapped the same tree again, and the blob built from that is byte-identical to it: the fixpoint.
