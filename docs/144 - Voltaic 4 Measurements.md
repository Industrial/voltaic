# Voltaic 4 measurements: the 3.1 baseline, the construct census, and the core-IR survey

**Status.** Batch B1 of `docs/138 - Voltaic 4 Plan of Plans.md`, written 2026-12-23 on the
`v3.1.0` tree (no compiler code differs between `v3.1.0` and the 4.0 branch point). It holds
three things that are measurements and not designs: the terseness baseline (#541), the
census that #536 needs before it removes anything (#536 leaf 1), and the survey of where the
parser's tree is consumed (#535 leaf 1). Nothing here is enforced.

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

| Corpus, measure | Generation 1 (doc 86, 2026-11-13) | `v3.0.0` | `v3.1.0` | `4.0.0` |
|---|---:|---:|---:|---|
| compiler, lines | 1.544x | 1.499x | 1.500x | to measure |
| compiler, tokens | 1.179x | 1.203x | 1.203x | to measure |
| compiler, characters | **1.002x** | **0.977x** | **0.977x** | to measure |
| examples, lines | 1.290x | 1.713x | 1.712x | to measure |
| examples, tokens | 1.197x | 2.370x | 2.368x | to measure |
| examples, characters | 1.045x | 1.799x | 1.798x | to measure |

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
