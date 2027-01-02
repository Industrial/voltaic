# Voltaic 4 measurements: the 3.1 baseline, the construct census, and the core-IR survey

**Status.** Batch B1 of `docs/138 - Voltaic 4 Plan of Plans.md`, written 2026-12-23 on the
`v3.1.0` tree (no compiler code differs between `v3.1.0` and the 4.0 branch point). It holds
three things that are measurements and not designs: the terseness baseline (#541), the
census that #536 needs before it removes anything (#536 leaf 1), and the survey of where the
parser's tree is consumed (#535 leaf 1). Nothing here is enforced. §1.4 adds the mid-turn
terseness measurement of 2026-12-28, and §1.5 the 4.0 tree's, every crate crossed, of
2027-01-02.

Batch 13 added two more on 2026-12-28, on the 4.0 branch: the compiler's own
`panic`/`diverge` baseline (§5, #540), which `crates/voltaic-cli/tests/certify.rs` does
enforce as a ratchet, and `voltaic lift`'s coverage of five real dependencies (§6, #533
leaf 1), which is a measurement only.

---

## 1. The terseness baseline (#541)

### 1.1 The method

Doc 86 §1.1's measurement had no script in the repository: its numbers are quoted in docs 86,
90, 97 and 102 and `docs/STATUS.md` declines to repeat them. **`scripts/terseness.py` is that
script, written now.** Run it from the root of a tree whose generated `src/` exists
(`./bootstrap.sh`):

```bash
python3 scripts/terseness.py          # the tables below, as markdown
python3 scripts/terseness.py --json   # the same numbers, per crate
```

It reproduces the *method* of doc 86 §1.1: code against code, comments stripped from both
sides, every crate in `seed/GENERATION`.

| Side | What is counted |
|---|---|
| Voltaic | the contents of the counted fences (`voltaic`, `vlt`) of every `vlt/**/*.vlt.md`, or a whole plain `.vlt`; prose is not code; `--` comment lines are dropped |
| Rust | every `src/**/*.rs` of the crate, with `//`, `///`, `//!` and `/* */` removed |
| Examples | `examples/*.vlt*` against `tests/golden/<name>.vrs`, the same way |

Blank lines are dropped on both sides. Three measures, each Rust over Voltaic: **lines**
(non-blank), **tokens** (identifiers, numbers, string and char literals, each punctuation
character, one regex applied identically to both sides) and **characters** (every character
of a non-blank line, indentation included, newline excluded). The generated Rust is
rustfmt-formatted at `tab_spaces = 2`, and Voltaic's indentation is two spaces, so
indentation is counted on both sides rather than argued about.

**It does not reproduce doc 86's absolute counts, and cannot.** That sweep ran on 13 crates in
`.sdx` source on 2026-11-13; the tree is now 17 crates and literate, the tokenizer of the
original is not recorded, and a prose-bearing `.vlt.md` has to be reduced to its code to be
comparable. The comparison with generation 1 is therefore of **shape** (the ratios), and the
`3.0.0` and `3.1.0` rows are comparable with each other and with every later run of the
script. The 4.0 row is produced by the same command (B14 / #541 leaf).

### 1.2 The table

| Corpus, measure | Generation 1 (doc 86, 2026-11-13) | `v3.0.0` | `v3.1.0` | 4.0, mid-turn (`49354530`) | 4.0 tree (`d18b4be5`) | `4.0.0` |
|---|---:|---:|---:|---:|---:|---|
| compiler, lines | 1.544x | 1.499x | 1.500x | 1.586x | 1.679x | at the release |
| compiler, tokens | 1.179x | 1.203x | 1.203x | 1.286x | 1.320x | at the release |
| compiler, characters | **1.002x** | **0.977x** | **0.977x** | **1.006x** | **1.024x** | at the release |
| examples, lines | 1.290x | 1.713x | 1.712x | 1.691x | 1.939x | at the release |
| examples, tokens | 1.197x | 2.370x | 2.368x | 2.358x | 2.876x | at the release |
| examples, characters | 1.045x | 1.799x | 1.798x | 1.787x | 2.011x | at the release |

The **mid-turn** column is `python3 scripts/terseness.py` on commit `49354530` (main,
2026-12-28), run for #541 before the release so the trend is on record. It is not the 4.0
figure: at that commit 9 of the 17 crates had crossed to the 4.0 surface (`voltaic-diag`
through `voltaic-driver` in `seed/GENERATION`; batch 8's eight are still 3.x), and the
examples are still in the 3.x spelling (batch 9). §1.4 separates the two halves. The
**4.0 tree** column is the same command on `d18b4be5` (main, 2027-01-02), with all 17
crates and the examples on the 4.0 surface; §1.5 has it per crate. The
`4.0.0` column is the same command on the release commit, pasted in by the release (§4, question 3).

Absolute counts on `v3.1.0` (17 crates): the compiler is 62,666 lines of Voltaic code, 587,963
tokens and 2,742,602 characters, against 94,027 lines, 707,362 tokens and 2,680,187 characters of
Rust. The 99 examples with a golden are 2,859 lines of Voltaic against 4,894 of Rust, and
the figure is after the script drops `--` comment lines inside blocks.
`v3.0.0` is 61,909 against 92,830 lines. Per crate, the character
ratio runs from 0.873x (`voltaic-fmt`) to 1.057x (`voltaic-seed`).

### 1.3 What the numbers say

- **Over the compiler's own source the character saving is still nothing, and it is slightly
  negative: 0.977x.** Generation 2's inference did not change that, between `3.0.0` and
  `3.1.0` nothing moved, and the gap to generation 1 (1.002x) is within what the changed
  method (indentation counted, prose excluded) explains. Doc 90's finding, that the types
  are what is left, has **not** been answered by generation 2 on this corpus.
- **Over the examples the saving is real: 1.8x in characters, 2.4x in tokens**, where
  generation 1 was 1.045x. The examples are programs written to show the surface, with
  inferred signatures; the compiler is a library whose published definitions must carry
  signatures (`require_signatures`, #170) and whose source is 8.7% signature lines at
  generation 1. **The corpus decides the answer, which is why #536 asks for a third corpus.**
- The line saving (1.5x) is unchanged from generation 1 (1.544x): it is layout, and layout
  does not move.
- 4.0's own goals (`not`/`and`/`or`, no `\`, no trailing `()`, `!` calls, macros as calls,
  `x = e`, plain records) are character-level deletions, so the 4.0 row is where they are
  seen or not seen. The prediction to check it against is that the compiler's character ratio
  rises above 1.0 and the examples' above 1.8.


### 1.4 The mid-turn measurement, split (#541)

Measured 2026-12-28 at `49354530`. The tree was bootstrapped with `./bootstrap.sh`, and the
`v3.1.0` figures beside it were re-run with the same script on a clean `v3.1.0` worktree,
reproducing §1.2's absolute counts exactly (62,666 lines of Voltaic, 94,027 of Rust).

| Crates | Measure | `v3.1.0` | mid-turn | |
|---|---|---:|---:|---|
| the 9 crossed to 4.0 | lines | 1.498x | **1.602x** | 49,957 → 55,592 lines of Voltaic |
| the 9 crossed to 4.0 | tokens | 1.202x | **1.305x** | |
| the 9 crossed to 4.0 | characters | 0.972x | **1.008x** | 2,173,765 → 2,496,521 characters |
| the 8 still 3.x | lines | 1.508x | 1.517x | |
| the 8 still 3.x | tokens | 1.208x | 1.208x | |
| the 8 still 3.x | characters | 0.996x | 0.997x | |

Per crossed crate, characters, `v3.1.0` → mid-turn: `voltaic-diag` 1.006x → 1.048x,
`voltaic-lexer` 1.022x → 1.064x, `voltaic-ast` 0.882x → 0.918x, `voltaic-parser` 0.988x →
1.028x, `voltaic-lattice` 0.980x → 1.022x, `voltaic-fmt` 0.873x → 0.896x, `voltaic-ts`
0.968x → 1.008x, `voltaic-emit` 0.982x → 1.016x, `voltaic-driver` 0.976x → 1.008x. Every
crossed crate moved up by 2.3 to 4.2 points; the uncrossed ones moved by at most 0.2. The
absolute sizes grew between the two commits (the driver by 30%, with the 4.0 migrator's own
rewrites), so the ratios are the comparison, not the counts.

**The examples, projected.** The 104 example sources were copied out of the tree and migrated
by the in-tree `voltaic migrate` (90 fully, 14 stopping at a rewrite with the prefix that
passed kept), and measured against the same goldens, which the migration leaves unchanged:
**1.825x lines, 2.719x tokens and 1.912x characters**, against 1.691x, 2.358x and 1.787x for
the same files in the 3.x spelling. Each migrated file still carries the window's
`@!voltaic::propagate` line, so the projection slightly understates what 4.0.0 will show.
The dry run over the same copy is the example in `docs/MIGRATION.md` §3.12.

**What this says, so far.** §1.3's prediction holds on both corpora: the compiler's character
ratio crosses 1.0 for the first time (1.008x on the crossed half, where generation 1 was
1.002x and 3.1 was 0.972x), and the examples' rises above 1.8 (1.912x projected). The
character saving over the compiler is still small. 4.0's deletions are punctuation and
markers (`\`, `()`, `::`, `&`, `mut`, `?`), and the types doc 90 named as what is left are
still written in the compiler's signatures; that is the finding the 4.0.0 row will confirm
or not.

### 1.5 The 4.0 tree, every crate crossed (#541)

Measured 2027-01-02 at **`d18b4be5`** (main), with all 17 crates in `seed/GENERATION`
marked `g4`, `examples/` and `tests/golden/` in the 4.0 spelling (batch 9), the compiler's
own sources crossed over `headers`, `propagate_default` and `mut` (#847), `async` and `const`
signatures inferred (#843) and `return` culled (#845). The tree was bootstrapped with
`./bootstrap.sh` and measured with `python3 scripts/terseness.py`, the method of §1.1
unchanged: code against code, the counted fences of every `crates/<crate>/vlt/**/*.vlt.md`
against every `crates/<crate>/src/**/*.rs`, prose, `--` lines, `//`, `///`, `//!`, `/* */`
and blank lines dropped on both sides.

| Corpus | Measure | Voltaic source | Generated Rust | Ratio | Generation 1 |
|---|---|---:|---:|---:|---:|
| compiler, 17 crates | lines | 75,641 | 126,983 | **1.679x** | 1.544x |
| compiler, 17 crates | tokens | 715,927 | 944,760 | **1.320x** | 1.179x |
| compiler, 17 crates | characters | 3,601,649 | 3,688,970 | **1.024x** | 1.002x |
| examples (99 with a golden) | lines | 2,522 | 4,890 | **1.939x** | 1.290x |
| examples (99 with a golden) | tokens | 13,156 | 37,832 | **2.876x** | 1.197x |
| examples (99 with a golden) | characters | 59,603 | 119,870 | **2.011x** | 1.045x |

Per crate:

| Crate | Voltaic lines | Rust lines | lines | Voltaic characters | Rust characters | characters |
|---|---:|---:|---:|---:|---:|---:|
| `voltaic-diag` | 818 | 1,338 | 1.636x | 34,010 | 36,010 | 1.059x |
| `voltaic-lexer` | 2,141 | 3,103 | 1.449x | 80,849 | 85,510 | 1.058x |
| `voltaic-ast` | 1,577 | 2,684 | 1.702x | 67,706 | 62,533 | 0.924x |
| `voltaic-parser` | 7,988 | 13,407 | 1.678x | 384,647 | 396,874 | 1.032x |
| `voltaic-lattice` | 11,069 | 19,368 | 1.750x | 530,690 | 544,309 | 1.026x |
| `voltaic-fmt` | 2,466 | 4,430 | 1.796x | 144,652 | 130,579 | 0.903x |
| `voltaic-ts` | 476 | 834 | 1.752x | 24,239 | 24,037 | 0.992x |
| `voltaic-emit` | 3,800 | 6,006 | 1.581x | 167,559 | 171,644 | 1.024x |
| `voltaic-driver` | 30,047 | 49,780 | 1.657x | 1,418,207 | 1,456,237 | 1.027x |
| `voltaic-lift` | 2,202 | 3,632 | 1.649x | 107,197 | 108,670 | 1.014x |
| `voltaic-fuzz` | 54 | 69 | 1.278x | 2,287 | 2,367 | 1.035x |
| `voltaic-bench` | 396 | 538 | 1.359x | 18,709 | 19,268 | 1.030x |
| `voltaic-mcp` | 326 | 498 | 1.528x | 16,517 | 17,911 | 1.084x |
| `voltaic-lsp` | 2,498 | 4,189 | 1.677x | 120,763 | 123,111 | 1.019x |
| `voltaic-dap` | 646 | 1,079 | 1.670x | 30,311 | 32,429 | 1.070x |
| `voltaic-cli` | 9,050 | 15,901 | 1.757x | 450,357 | 474,135 | 1.053x |
| `voltaic-seed` | 87 | 127 | 1.460x | 2,949 | 3,346 | 1.135x |
| **total** | **75,641** | **126,983** | **1.679x** | **3,601,649** | **3,688,970** | **1.024x** |

Split as §1.4 split it: the nine crates that had crossed at mid-turn are now 1.672x lines and
1.019x characters (1.602x and 1.008x then), and the eight batch 9 moved are 1.706x and
1.043x (1.517x and 0.997x in the 3.x spelling).

The same command on `eafe9807` (main, 2026-12-31), the first commit with every crate marked
`g4` but before #843, #845 and #847, gave 1.655x lines, 1.316x tokens and 1.025x characters
over the compiler, and 1.940x, 2.872x and 2.010x over the examples. Those three changes
moved lines by 2.4 points and left characters where they were.

**What this says.**

- **Over the compiler, the character saving is 1.024x: 2.2 points above generation 1's
  1.002x and 4.7 above 3.1's 0.977x.** It is the first whole-compiler figure above 1.0, and
  it is still small. Three crates remain below 1.0 (`voltaic-fmt` 0.903x, `voltaic-ast`
  0.924x, `voltaic-ts` 0.992x); `voltaic-ast` is data declarations, which are types, which is
  doc 90's point.
- **Lines are 1.679x against generation 1's 1.544x and 3.1's 1.500x.** §1.3 called the line
  saving layout and expected it not to move; across the turn it moved by 18 points.
- **The examples are 2.011x in characters and 2.876x in tokens**, above §1.4's projection
  (1.912x and 2.719x), as §1.4 expected: no example carries the window's
  `@!voltaic::propagate` line any more.
- §1.3's prediction holds on both corpora: the compiler above 1.0, the examples above 1.8.
  Doc 86 §1.1's conclusion holds as well. The character gap between Voltaic and its Rust
  is still almost entirely the types the compiler's signatures write, and 4.0 deleted
  punctuation, not types.
- The absolute counts are not comparable with §1.2's `v3.1.0` counts as a size change: the
  compiler grew from 62,666 to 75,641 lines of Voltaic during the turn, so the ratios are the
  comparison, not the counts.

---

## 2. The construct census (#536 leaf 1)

### 2.1 What was built

`crates/voltaic-cli/tests/construct_coverage/census.rs`, registered from
`construct_coverage.rs`, run as
`VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test construct_coverage census -- --nocapture`.
It **asserts only that its corpora lex**; it prints the table, and with `VOLTAIC_UPDATE=1`
writes it to **`docs/CONSTRUCT_CENSUS.md`**. Enforcing a budget is batch B14.

- **A construct is a reachable row of `docs/GRAMMAR.md`** (152 rows graded `SUGARED` or
  `PASSTHROUGH`). That answers #536 RESEARCH 1. The witness for a row is the one
  `construct_coverage.rs` already defines to demand an example, so the census and the
  coverage gate cannot disagree about what a construct looks like.
- **Three corpora**, the owner's ruling of 2026-12-23 on the third: the compiler's own
  `vlt/` (269 files), `examples/` (101) and the nixos-dotfiles Voltaic tools at
  `~/.dotfiles/rust/tools` (253 files; read only; override with
  `VOLTAIC_CENSUS_DOTFILES`). Where that directory is absent the column reads `n/a`.
- **A cell is the number of files in which the witness holds**, not occurrences. A witness
  is a boolean per file, and an occurrence count would need each witness rewritten as a
  counter. Files-with is the measure `keyword_usage.rs` already uses for the same
  question.

### 2.2 What it shows, and what it cannot yet

Of 152 constructs: **79 are used nowhere in the compiler's source, 93 nowhere in the
dotfiles corpus, 70 in neither, and 13 in none of the three** (the examples included).
Of the 70 used in neither real corpus, 58 appear in at most one example, which is the
shape of a feature that exists because its own example exists. The ones #503 named first
as candidates: *operator declaration* 0 / 1 / 0, *broadcasting* 0 / 1 / 0, *pattern synonyms*
6 / 1 / 1 (the compiler uses them), *ranged integers*
0 / 1 / 0, *functional update through a path* and *the composed selector* (the optics rows) 0 / 1 / 0, and the refinement rows (*refined parameters, refined types, measures,
postconditions*) 0 / 0 / 0.

**Three limits to read before ruling on any removal:**

1. **Only 81 of 253 dotfiles sources lex under this tree's lexer.** The rest are written in
   an older surface (the dotfiles pin an exact Voltaic version) and are counted in the
   corpus size and in no cell. The column is the corpus's *current-syntax* share and
   undercounts; re-run it against the dotfiles after they adopt 3.1.0.
2. **Several witnesses are older than the surface they witness** (*Structs (braced)* is 0
   everywhere though the examples declare records; *Method calls, field access* is 0 in
   the examples). A 0 can mean the witness has stopped matching, and not that nobody uses
   the construct. `construct_coverage` still passes because the wider test corpora match.
   Each removal candidate's row needs its witness checked by hand before it is ruled on,
   which is #536 leaf 2.
3. **It counts files, so a construct used 400 times in one file reads 1.**

---

## 3. The core-IR survey (#535 leaf 1)

The decision to build a core IR in 4.0 waits for the owner (plan B11). This is the survey
that decision needs.

### 3.1 The premise holds

#535's premise was *"features land today as passes in `voltaic-driver` over the surface
tree"*, flagged unverified. **It is true.** `compile_tree.vlt.md`, `check.vlt.md` and
`compile_dir.vlt.md` all do the same four steps: `voltaic_parser::parse_source` produces a
`Program`; `voltaic_driver::annotate::analyse_at (&mut program)` mutates it; the result is
checked for `open` refusals; `voltaic_emit::emit_with_map (&program)` prints it. There is
no intermediate representation: **the surface tree is the one structure all of the compiler's
middle reads and rewrites.** The emitter does not print what the author wrote but what the
passes left in the same tree.

### 3.2 Where the tree is consumed

`voltaic-ast` is 1,572 lines of code (data, no logic). Its consumers, by crate (code lines of
Voltaic):

| Crate | Lines | Reads the AST for |
|---|---:|---|
| `voltaic-parser` | 7,395 | produces it |
| `voltaic-driver` | 20,570 | the passes, below; also `lint`, `hash`, `cache`, `schema`, `python`, `kani` |
| `voltaic-lattice` | 10,941 | inference over the surface tree: `collect`, `solve_with`, `capabilities`; 43 of its files name `voltaic_ast` |
| `voltaic-emit` | 3,890 | the printer; 15 files name it |
| `voltaic-fmt` | 2,107 | the formatter, over the parsed tree with trivia |
| `voltaic-ts` | 526 | a second printer (TypeScript), `data`, `type`, `const` only |
| `voltaic-lift` | 1,969 | Rust in, `.vlt` out; builds a `Program` and prints it |
| `voltaic-lsp` | 2,480 | hover, inlay hints, code actions; 4 files |
| `voltaic-cli` | 6,703 | seven files; `migrate`, `explain`, `sig` |

### 3.3 The passes

`annotate::analyse_at` runs, over one `&mut Program`, in this order (before it, `settle`
runs `attach`, `resolve_names`, and `visit::rewrite_program LocalReceivers`). Code lines
per module are for the whole module, which for the mixed ones includes their checks:

| Kind | Passes (code lines) | What they do to the tree |
|---|---|---|
| **Desugarings** (rewrite the tree toward Rust) | `attach` 580, `names` 257, `visit` 335, `unite` 50, `open_record` 489, `lowering::erase` (505, with the oracles), `resumable_machine` 401 and `resumable` 524, `specialise` 482 and `specialise_sites` 388, `wrapped` 496, `parameter` 294, `colourless` 356, `arrow` 109, `discharge::propagate` and `discharge` 602, `broadcast` 215, `ranged` 64, `const_eval` 464, `typed_hole` 30, `assertion` 376, `refine` 580 | replace a surface construct by core Rust-shaped syntax in place |
| **Checks** (leave the tree alone, add diagnostics) | `linear` 717, `parallel` 87, `conversion` 160, `via` 96, `lazy` 171, `suspend` 329 | read the tree |
| **Exports** (read the tree, write elsewhere) | `python` 448, `schema`, `hash`, `kani` | produce a second artifact |

The desugarings and mixed passes above sum to roughly **11,800 lines of the driver's 20,570**
(the table's own modules, 11,797 counted). The rest of the driver is the cache, the
sidecar and migration machinery, `lint` and the driver's public surface.

### 3.4 What a core would replace, and what it would not

- **It would replace** the desugaring passes' *shape*: today each is a bespoke tree walk
  (`visit`, `alpha` and `capture` are shared walkers) that rewrites
  `Program` in place and must leave it something `voltaic-emit` can still print. With a core,
  each pass becomes a function *surface node to core*, and the emitter prints core only.
  The emitter's 3,890 lines would shrink where it today prints constructs that are already
  gone by the time it runs; the clearest target is the node kinds the passes
  introduce solely for the emitter's benefit.
- **It would not remove** Lattice (10,941 lines), which infers over the surface tree today and
  would need to choose to infer over core or over surface. Diagnostics must point at what
  the author wrote (#535 RESEARCH 3), which is the argument for inference over the surface
  and a core below it. **It would not remove the checks** (`linear` is 717 lines of analysis
  with no desugaring in it), nor `fmt`, `ts`, `lift` or `lsp`, which consume the *surface*
  tree and must keep doing so: the formatter has to print what the author wrote, trivia and
  all.
- **Comments** (#535 RESEARCH 4) are trivia on surface nodes. A core would carry spans back
  to its surface node and take comments from there at print time, which is what the
  source map already does for rustc diagnostics; it adds a correctness obligation and removes
  none.
- **The byte-identical gate** that #535 requires is available: `tests/golden/*.vrs`,
  `generated_snapshot.rs` and the 17 generated crates are an exact-text corpus, and a
  refactor of this kind is exactly what they exist to hold.

### 3.5 The measure, and a recommendation

#535 RESEARCH 5 asks to *name the measure*. The honest bound is **the lines of desugaring
passes that a core definition makes redundant**, not the 11,800 above: a pass that becomes a
function *surface to core* is still a pass. Plausibly a core removes the walk machinery and the
"leave it printable" obligations, not the lowering logic, so the saving is a fraction of
that figure. It is a fraction that this survey cannot size without prototyping one pass.

**Recommendation (for plan B11; the owner decides).** Do **not** build the core in 4.0. The
premise is true, so the idea is sound, but 4.0 already carries every surface change of
#506-#521 as rewrites over this same tree, and each of them lands more cleanly *before* a
restructure of the middle than concurrently with one. Take #535 leaf 1's go/no-go as **no-go
for 4.0, and revisit at 4.1** with one pass (`broadcast`, 215 lines, or `ranged`, 64)
prototyped as surface-to-core with byte-identical goldens, which sizes the saving for the price of
a day and not a quarter. If the owner wants it in 4.0 regardless, the first leaf is that
prototype, and it should run after B13 (the last surface change) so the passes have
stopped moving.

---

## 4. Open questions

1. **Should the census count occurrences?** Files-with is cheap and matches
   `keyword_usage.rs`, and it cannot tell a construct used once from one used a thousand
   times. *Recommend:* no, until a removal ruling turns on it; #536 leaf 2 can count the
   two or three candidates by hand.
2. **Should the census report be gated for staleness?** It is not compared, because its
   third column depends on a directory outside the repository. *Recommend:* keep it
   ungated and regenerated at each release (the B14 leaf), unlike `COPY_SIZE.md`, whose
   corpus is in-tree.
3. **Where does the 4.0 terseness row come from?** *Recommend:* the same script at the
   release commit, pasted into §1.2 by the batch that closes #541.

---

## 5. The compiler's own certificate (#540)

Doc 138 §5 reduced #540 for 4.0 to a baseline per crate, a ratchet that fails on any
increase, and the exception list in `docs/STATUS.md`; driving a crate to zero is 4.x work.
That is what was built, and this section is the baseline it starts from. #500 is closed and
the solver stayed: `voltaic sig --deny` and Lattice's row walk are both in the tree.

### 5.1 What is measured

`voltaic sig --deny panic,diverge crates/<crate>/vlt` for every crate with a `vlt/`, in one
run. Each refusal names a definition and the denied effects its inferred row carries. One
line per definition and effect is recorded in `crates/voltaic-cli/tests/certify/exceptions.txt`,
keyed by file and definition name, not line, so an edit above a definition does not move it.

| | |
|---|---|
| the gate | `crates/voltaic-cli/tests/certify.rs`, in `voltaic-cli`'s `:test`, so CI runs it; its moon inputs already include `/crates/*/vlt/**/*` |
| a new exception | fails; `VOLTAIC_UPDATE` will not add it, so it is written into the list by hand and reviewed as a line in the diff |
| an exception that is gone | fails; `VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test certify` removes it, then fails like every updatable corpus |
| the reasons | `crates/voltaic-cli/tests/certify/reasons.txt`, one per crate with an exception, checked to match the list |
| the table | `docs/STATUS.md` § Certification, rendered by `status.rs` from the two files |
| its cost | one debug `voltaic sig` run over all 17 crates: 7–10 s on this machine, measured in the test |

### 5.2 The baseline, 2026-12-28

| Crate | `panic` | `diverge` |
|---|---:|---:|
| `voltaic-ast` | 0 | 10 |
| `voltaic-bench` | 0 | 6 |
| `voltaic-cli` | 5 | 87 |
| `voltaic-dap` | 0 | 8 |
| `voltaic-diag` | 0 | 5 |
| `voltaic-driver` | 16 | 635 |
| `voltaic-emit` | 1 | 116 |
| `voltaic-fmt` | 0 | 77 |
| `voltaic-fuzz` | 0 | 0 |
| `voltaic-lattice` | 0 | 274 |
| `voltaic-lexer` | 18 | 39 |
| `voltaic-lift` | 0 | 27 |
| `voltaic-lsp` | 0 | 59 |
| `voltaic-mcp` | 1 | 0 |
| `voltaic-parser` | 89 | 230 |
| `voltaic-seed` | 0 | 2 |
| `voltaic-ts` | 0 | 16 |
| **total** | **130** | **1,591** |

1,624 definitions are refused in all. `voltaic-fuzz` passes both. `voltaic-mcp` passes
`--deny diverge`, and eleven crates pass `--deny panic`.

### 5.3 What the numbers say

- **`diverge` has three sources, in similar shares.** Of the 1,591 definitions, 472 hold a
  `loop` with no termination proof, 544 recurse in a way Lattice does not read as structural
  (51 do both), and 626 only reach a diverging callee. The compiler iterates with cursor
  `loop`s and walks its trees by mutual recursion, so `diverge` freedom needs a bounded
  iteration form and a termination argument that crosses functions. Neither is a 4.0 change,
  which is why doc 138 §5 moved the targets out.
- **At least two `diverge` witnesses are false positives, and they are Lattice bugs.** In
  `voltaic-lexer`, `Cursor.starts_with` calls `str::starts_with` on a slice and is read as
  recursing on itself; in `voltaic-ts`, `arity` calls `Option::map` and is read as calling
  the file's own `map`. A method call is matched to a same-named definition by name alone.
  Fixing it shrinks the list, which the ratchet then asks to be recorded.
- **`panic` counts calls, not operations.** It is `unwrap`, `expect`, `unwrap_err`, `must`,
  a `!` discharge, a broadcast whose shapes may not match, and a runtime-checked promise
  (`PANICKING` in `crates/voltaic-lattice/vlt/infer_row.vlt.md`). Indexing, slicing and
  arithmetic overflow are not counted, so the eleven crates at zero are
  panic-free *as inferred*, not panic-free.
- **The parser holds two thirds of the `panic` rows** (89 of 130): `.expect` on token-stream
  invariants deep in the descent, inherited by every caller that reaches one. Its `diverge`
  count is the one #540's honest limit already expected: a parser loops and recurses.

### 5.4 Choices made without a ruling

The owner ruled on 2026-12-28 that #540's targets follow doc 138–144 as written; these are
the choices that implementing them needed, each open to veto at review:

1. **The target is the baseline**, not zero, per doc 138 §5. No crate is rewritten.
2. **The ratchet is per definition and effect**, not a count per crate, so trading one
   panicking definition for another fails too.
3. **A shrink must be recorded**, not merely allowed: the list is held equal to the tree, so
   `STATUS.md`'s numbers are always the compiler's.
4. **The gate is a test in `voltaic-cli`'s `:test`**, not a new moon task or CI job, because
   that task already runs in CI with the right inputs and a second task would duplicate them.
5. **Reasons are per crate**, written by hand. Lattice gives `diverge` a witness but `panic` no
   provenance (doc 93 §10.12), so a per-definition reason could not be generated.

---

## 6. `voltaic lift` on five dependencies (#533 leaf 1)

#533 asks whether `sig --deny` can cover a crate's dependency closure by lifting each
dependency and inferring its rows, with anything unliftable counted as unknown. Its leaf 1 is
to measure what fraction of a real dependency lifts before designing anything; the owner then
decides whether to continue or record a decline.

### 6.1 Method

`scripts/lift_coverage.py` copies each crate's `src/` from the local cargo registry and runs
`voltaic lift --json` (the tree's compiler, 2026-12-28) on every file, then reads the lift's
own report and the lifted `.vlt`:

```bash
python3 scripts/lift_coverage.py --voltaic target/debug/voltaic --out .tmp/lift \
  ~/.cargo/registry/src/index.crates.io-*/{itoa-1.0.19,serde_core-1.0.230,smallvec-1.16.5,strsim-0.11.1,unicode-ident-1.0.27}
```

The five are in this repository's own `Cargo.lock`, and were chosen for spread: two the
ticket names (`itoa`, and `serde_core`, which holds serde's traits since serde split), a
crate built on `unsafe` and generics (`smallvec`), a plain algorithmic crate (`strsim`), and
one that is mostly tables (`unicode-ident`).

### 6.2 Results

| Crate | Files | Rust lines | Items | Kept whole | Statements kept | Round trip | Lines in `rust` | Definitions clean | Definitions with `rust` | `fn`s kept whole |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `itoa-1.0.19` | 2 | 439 | 40 | 33 (82%) | 2 | 2/2 | 96% | 2 | 1 | 13 |
| `serde_core-1.0.230` | 19 | 10873 | 481 | 411 (85%) | 6 | 19/19 | 98% | 44 | 4 | 536 |
| `smallvec-1.16.5` | 4 | 3769 | 191 | 110 (58%) | 48 | 4/4 | 82% | 56 | 36 | 172 |
| `strsim-0.11.1` | 1 | 1109 | 42 | 16 (38%) | 6 | 1/1 | 93% | 10 | 3 | 105 |
| `unicode-ident-1.0.27` | 2 | 962 | 18 | 7 (39%) | 2 | 2/2 | 98% | 0 | 2 | 0 |
| **total** | **28** | **17152** | **772** | **577 (75%)** | **64** | **28/28** | **94%** | **112** | **46** | **826** |

*Lines in `rust`* is the share of the lifted `.vlt`'s code lines (comments and blank lines
out) that sit inside a `rust` block; *definitions* are the lifted signatures, split by
whether their body holds a `rust` block; *`fn`s kept whole* counts the functions inside
items kept whole. The definition counts read the `.vlt`'s layout, not a parse.

| Why kept | `itoa` | `serde_core` | `smallvec` | `strsim` | `unicode-ident` | total |
|---|---:|---:|---:|---:|---:|---:|
| macro definition or call | 18 | 145 | 13 | 0 | 0 | 176 |
| impl or type with a `where` clause | 0 | 110 | 31 | 4 | 0 | 145 |
| attribute (`cfg`, `inline`, `cfg_attr`, …) | 8 | 61 | 26 | 0 | 0 | 95 |
| generics the surface cannot spell | 0 | 26 | 19 | 5 | 0 | 50 |
| statement: path, expression or pattern with no lifted form | 2 | 4 | 34 | 1 | 2 | 43 |
| lifted form does not build, or not to the same Rust | 0 | 7 | 19 | 11 | 1 | 38 |
| type with no `#[derive]` | 2 | 24 | 2 | 0 | 2 | 30 |
| trait | 2 | 21 | 4 | 0 | 0 | 27 |
| module | 2 | 17 | 4 | 1 | 1 | 25 |
| other | 1 | 2 | 6 | 0 | 3 | 12 |

### 6.3 What the numbers say

- **Every file round-trips, and almost nothing is lifted.** 28 of 28 files build back to the
  same Rust, which is doc 129's guarantee working. But 94% of the lifted code is still Rust
  in a `rust` block, 75% of the items are kept whole, and 826 functions sit inside kept items
  against 158 lifted definitions. By lines, `voltaic lift` turns about 6% of these
  dependencies into Voltaic.
- **What keeps it is not the expression fragment.** Macros (176), `where` clauses on impls
  and types (145) and attributes such as `#[inline]` and `#[cfg]` (95) are 64% of what is
  kept. All three are item-level forms doc 129 §7 does not list as next steps; real crates
  lean on them far more than the goldens §6.1 there was measured on.
- **A lifted definition's row is not yet a certificate.** `voltaic sig --deny panic,diverge`
  over the lifted `strsim` reports *"no definition carries panic, diverge"*, yet
  `generic_hamming` holds a `loop` inside its `rust` block: the row walker does not see
  into a block, which doc 93 §10.12 lists as a blind spot. Of `strsim`'s ten clean
  definitions, eight reach a kept item through a call. For #533 a `rust` block, and every
  definition that reaches one, must count as unknown, and on these five crates that is
  nearly all of them.
- **RESEARCH 2's answer, for today's lifter:** the result is almost everything unknown.
  `smallvec` comes closest to useful, with 56 clean definitions, because its methods are
  ordinary code inside impls that do lift.

### 6.4 Where this stops

Leaf 1's gate is an owner decision: proceed to leaf 2 or record a decline. Docs 138–144
propose no threshold for it (doc 138 §5 says only that *"a decline is recorded"*), so this
document does not make it. What the decision needs:

- **Proceed** means widening `voltaic lift` to macros, `where` clauses and attributes first,
  since on these numbers row inference over lifted dependencies would certify close to
  nothing, and making `sig --deny` treat a `rust` block as unknown, without which the gate
  would certify code it has not read.
- **Decline** would record in `docs/DECLINED.md` that rows stop at the crates.io boundary,
  with this measurement as the reason, and leave rustdoc import (#45) as the only source of
  dependency facts (types, not effects).

**The owner's ruling, 2026-12-31: continue.** Leaves 2 and 3 go ahead for 4.0.0, and no
decline is recorded in `docs/DECLINED.md`. The numbers above stand as the expectation: on
today's lifter the closure gate refuses nearly every real dependency, and that is the honest
answer, since a row it could not read is one it must not certify. The second bullet above
is how leaf 2 is built: a `rust` block, and every definition holding one, is unknown and fails
the gate. The first is not a precondition but the follow-up that shrinks the refusals;
widening `voltaic lift` to macros, `where` clauses and attributes needs no change to the gate.
The design is doc 93 §10.20.
