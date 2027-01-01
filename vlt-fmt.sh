#!/usr/bin/env bash
# Format — or `--check` — every `.vlt` that is meant to be canonical.
#
# Plan 73. `voltaic fmt` existed from plan 34 and was in **no** gate: `moon run
# :format` is treefmt, which has no `.vlt` formatter at all, and the only
# `fmt --check` among the moon tasks is `cargo fmt --check` for Rust. So the
# project's own formatter had never been run over the project's own `.vlt`
# except by hand. Two things followed: `crates/voltaic-ast/vlt` had 50 of 53
# files non-canonical, and a formatter bug that **deleted a member's
# visibility** survived unnoticed (plan 73 §10).
#
# **One definition of the corpus, used twice.** `moon run :vlt-format` and
# `:vlt-format-check` both call this script, because two task bodies would be
# two exclusion lists free to drift — the one-predicate-two-positions defect
# plan 34 §10.31 found five times and plans 61, 69 and 70 each found again.
#
#     ./vlt-fmt.sh            # format in place
#     ./vlt-fmt.sh --check    # fail if anything is not canonical
set -euo pipefail

cd "$(dirname "$0")"

# **What is excluded, and why.** Measured rather than assumed: every tracked
# `.vlt` was run through `fmt --check` and classified, which gave 181
# canonical, 59 that do not parse, and 5 that parse but are deliberately
# unformatted. Every one of the 64 falls in this list, and the list contains
# nothing else.
#
# - `crates/voltaic-cli/tests/ui/` (48) — diagnostics fixtures. Most are
#   *supposed* not to parse; that is what their `.stderr` records.
# - `crates/voltaic-cli/tests/migrate/v2/` — the 57 examples of the `v2.0.0` tag, which
#   `migrate_v2.rs` migrates (Industrial/voltaic#640). They are 2.0 source: most do
#   not parse, and formatting the rest would delete the test.
# - `tests/unreachable/` (5) — constructs the grammar does not reach, kept as
#   witnesses that it does not reach them.
# - `tests/probes/` — the heimdall probe corpus (`scripts/probes.sh`). A red
#   probe is a program the compiler cannot yet handle, so it may not parse.
# - `crates/voltaic-lexer/tests/macro_body/` (4) — **lexer** fixtures for
#   verbatim macro bodies, read as token streams: an unclosed body and a
#   bare top-level binding are the point, and neither is a program.
# - `crates/voltaic-fmt/tests/fmt/` (7) — the formatter's **own** fixture pairs:
#   an input beside its `.canonical.vlt` expectation. Formatting the inputs
#   would delete the test.
# - `crates/voltaic-cli/tests/hash/` — the content-hash corpus (Industrial/voltaic#55).
#   Its `b.vlt` files are the unformatted, commented and respelled twins that
#   must hash like their `a.vlt`; formatting them would delete the test.
# - `crates/voltaic-mcp/tests/fixtures/` (2) — includes `unformatted.vlt`, whose
#   whole purpose is to be unformatted so the MCP format tool has something to
#   change.
# - `examples/lexical.vlt` — the one example about **lexing**, containing
#   constructs the parser rejects such as `[0, ...rest, 9]`. Plan 64 §2
#   already names it as the exception.
# - `crates/voltaic-cli/tests/check/syntax.vlt` — a deliberate parse error. The
#   other nine files in that directory are canonical and are **not** excluded,
#   which is why this is a file and not a directory.
#
# Three more files were excluded until Industrial/voltaic#18 was fixed, because
# `voltaic fmt` printed a `data` field's type variable as the Rust generic
# (`Option<a>` as `Option<A>`): `field_escape_rejected.vlt`, `closure_form.vlt`
# and `benchmarks/pairs/specialised_closure.vlt.md`. They are formatted again.
#
# `crates/voltaic-cli/tests/migrate/unformatted.vlt` is excluded because
# `voltaic migrate` must refuse it for not being canonical (Industrial/voltaic#35);
# formatting it would delete the test. `retired.vlt` beside it is written in
# spellings row 99 deleted, so it does not parse, which is its point, and so is
# `type_arguments.vlt` (angle type arguments, which migrate respells), `retired_self.vlt` (#320's `self`, which migrate respells), `composition.vlt`, `unspellable.vlt`, `ladder_pipe.vlt` and `multi_pipe.vlt`, and #632's `do_block.vlt`, `mixed_hole.vlt`, `mixed_brace.vlt` and `mixed_literal.vlt` (2.0 inputs holding `export`); `pipeline.vlt` is a receiver-last input that migrate rewrites.
#
# `crates/voltaic-cli/tests/require_signatures/` was excluded until #170 was
# fixed, because `voltaic fmt` dropped `export` from an unsigned definition and
# would have turned that positive control into a private method.
# - The inputs of `voltaic migrate --headers`, `--it`, `--members`,
#   `--receivers` and `--simplify` under `crates/voltaic-cli/tests/migrate/`,
#   and the outputs that keep a signature's `&self`, are written in `self`,
#   which Industrial/voltaic#320 deleted: those transforms read the retired
#   spelling, so their fixtures must too. `voltaic fmt` refuses it (VLT0118).
#   So do `crates/voltaic-lattice/tests/modes/{record_fields,statement_forms}.vlt`,
#   which that crate walks without the driver's `attach`, where only `self` is a
#   receiver.
# - `docs/canonical/variants.vlt` — the reference corpus rewritten into the
#   layouts `voltaic fmt` must fold back; `docs/canonical/check.sh` formats a
#   copy of it and compares the result to `canonical.vlt`, which is in the
#   corpus above.
# - `crates/voltaic-seed/tests/fixtures/` (a crate the seed must reject) and
#   `crates/voltaic-cli/tests/unread_callee/vlt/` (published without sidecars on purpose, #579) and
#   `crates/voltaic-cli/tests/lint/prefix_after_callee.vlt.md` (the lint is about the spelling the formatter rewrites).
# - `crates/voltaic-cli/tests/cross_file_features/` (#530): a two-crate workspace whose
#   sidecars only mean something with the other files beside them, which a
#   per-file `fmt --check` and `sidecars_current.rs`'s isolated probe each read
#   differently; `cross_file_features.rs` regenerates them with `gen --workspace`.
# - The literate fixtures under `crates/voltaic-cli/tests/fmt_literate/`,
#   `crates/voltaic-driver/tests/literate/` and `crates/voltaic-lsp/tests/literate/`:
#   a page `fmt` must change, the translation's rule cases, and a broken buffer.
#   Every other tracked `.vlt.md` is held to the formatter here (doc 137 §3).
# - `crates/voltaic-cli/tests/migrate4/shadow_*.vlt.md` (#516): the inputs are the
#   member shadows `voltaic fmt` refuses with VLT0302, and the `.migrated` pages
#   are `shadow_rename`'s output exactly as it writes it, which `migrate4.rs`
#   compares byte for byte.
# - `crates/voltaic-cli/tests/migrate4/headers/instances.migrated.vlt.md` (#698):
#   `headers`'s output as it writes it. Each block lands under its type with the
#   blank line before the next one-line `data`, which the formatter removes and
#   the migrator's `canonical` deliberately never moves; `voltaic fmt` after the
#   migration is doc 142 §6.3's step, not the rewrite's.
# - `crates/voltaic-cli/tests/migrate4/culled/synonym.migrated.vlt.md` (#536):
#   `synonym`'s output as it writes it. Writing a synonym out keeps the column the
#   equations' `=` were aligned to, which the formatter re-aligns; `migrate4_culled.rs`
#   compares the page byte for byte.
# - `crates/voltaic-cli/tests/migrate4/retired/retired_with.migrated.vlt.md` (#526):
#   `with`'s output as it writes it. The lambda stays on the line under the `=` it
#   was written under, which the formatter joins onto the `=` line;
#   `migrate4_retired.rs` compares the page byte for byte.
# - `crates/voltaic-cli/tests/migrate4/retired/retired_return.migrated.vlt.md` (#526):
#   `return`'s output as it writes it. A `| _ =` row it adds is not aligned to the rows
#   above it, which the formatter re-aligns; `migrate4_retired.rs` compares the page
#   byte for byte.
# - `crates/voltaic-lsp/tests/navigate/dotted.vlt.md`: its last code block has no
#   closing fence, so the page's trailing newline is not the formatter's to keep.
# - `crates/voltaic-lsp/tests/evaluate/inner_shapes.vlt.md`: its record literal is
#   spread over lines on purpose (`evaluate.rs` checks a multi-line right-hand side
#   gets a lens), and the formatter joins a short 4.0 record onto one line.
#
# **Only crates marked `g4` in `seed/GENERATION` are checked** (doc 138 §3.4
# batch 6 A, Q3; doc 142 §5.3). The formatter prints each Voltaic 4 spelling in
# its canonical form, and a crate's own `vlt/` is held to it once its line reads
# `g4`; a crate still `g2` keeps its 3.x source as it is until it crosses. The
# fixtures outside the crates' `vlt/` are checked whatever their spelling.
EXCLUDE='^(crates/voltaic-cli/tests/migrate/v2|crates/voltaic-cli/tests/fmt_literate|crates/voltaic-driver/tests/literate|crates/voltaic-lsp/tests/literate|crates/voltaic-cli/tests/ui|crates/voltaic-cli/tests/cross_file_features|crates/voltaic-cli/tests/edition|crates/voltaic-driver/tests/edition|crates/voltaic-cli/tests/hash|tests/unreachable|tests/probes|crates/voltaic-lexer/tests/macro_body|crates/voltaic-fmt/tests/fmt|crates/voltaic-mcp/tests/fixtures|crates/voltaic-seed/tests/fixtures)/|^docs/canonical/variants\.vlt$|^examples/lexical\.vlt$|^crates/voltaic-cli/tests/check/(syntax|column_in_line)\.vlt$|^crates/voltaic-cli/tests/check/literate\.vlt\.md$|^crates/voltaic-lsp/tests/navigate/shapes\.vlt(\.md)?$|^tests/skeleton/shapes\.vlt$|^crates/voltaic-cli/tests/run/(dot_chain_lines|or_pattern|short_lambdas|leading_dot_list_argument)\.vlt$|^crates/voltaic-cli/tests/migrate/(attributes|generation_one|data_old|unformatted|export_pub|interpolation|retired|retired_else|retired_try|composition|unspellable|ladder_pipe|multi_pipe|compound|pipeline|type_arguments|assoc_generic|retired_self|retired_self_triple|do_block|mixed_hole|mixed_brace|mixed_literal)\.vlt$|^crates/voltaic-cli/tests/migrate/(headers|it|it_capture|it_pub|members[a-z_]*|receivers[a-z_]*|simplify)(\.migrated|\.simplified)?\.vlt$|^crates/voltaic-lattice/tests/modes/(record_fields|statement_forms)\.vlt|^crates/voltaic-cli/tests/(unread_callee/vlt/|lint/prefix_after_callee\.vlt)|^crates/voltaic-cli/tests/migrate4/shadow_[a-z]+(\.migrated)?\.vlt\.md$|^crates/voltaic-cli/tests/migrate4/headers/instances\.migrated\.vlt\.md$|^crates/voltaic-cli/tests/migrate4/culled/synonym\.migrated\.vlt\.md$|^crates/voltaic-lsp/tests/navigate/dotted\.vlt\.md$|^crates/voltaic-lsp/tests/evaluate/inner_shapes\.vlt\.md$'
EXCLUDE="$EXCLUDE|^crates/voltaic-cli/tests/migrate4/retired/retired_(with|return)\\.migrated\\.vlt\\.md\$"
NOT_G4="$(awk '!/^#/ && NF >= 3 && $3 != "g4" { print $1 }' seed/GENERATION | paste -sd '|')"
if [ -n "$NOT_G4" ]; then
    EXCLUDE="$EXCLUDE|^crates/($NOT_G4)/vlt/"
fi

mapfile -t FILES < <(git ls-files '*.vlt' '*.vlt.md' | grep -vE "$EXCLUDE")

if [ "${#FILES[@]}" -eq 0 ]; then
    echo "error: no .vlt files matched; the exclusion pattern or the corpus moved." >&2
    exit 1
fi

# A floor, so a broken glob cannot pass by formatting nothing. The corpus was
# 181 files at plan 73; this guards the order of magnitude, not the count.
if [ "${#FILES[@]}" -lt 100 ]; then
    echo "error: only ${#FILES[@]} .vlt files matched, expected well over 100." >&2
    exit 1
fi

exec cargo run -q -p voltaic-cli -- fmt --existing-sidecars "$@" "${FILES[@]}"
