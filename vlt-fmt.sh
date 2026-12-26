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
# - The literate fixtures under `crates/voltaic-cli/tests/fmt_literate/`,
#   `crates/voltaic-driver/tests/literate/` and `crates/voltaic-lsp/tests/literate/`:
#   a page `fmt` must change, the translation's rule cases, and a broken buffer.
#   Every other tracked `.vlt.md` is held to the formatter here (doc 137 §3).
# - `crates/voltaic-cli/tests/migrate4/shadow_*.vlt.md` (#516): the inputs are the
#   member shadows `voltaic fmt` refuses with VLT0302, and the `.migrated` pages
#   are `shadow_rename`'s output exactly as it writes it, which `migrate4.rs`
#   compares byte for byte.
# - `crates/voltaic-cli/tests/migrate4/{macro_call,bang_call}/*.migrated.vlt.md`
#   and `run/bang_call.vlt.md` (#510, #509): written in the 4.0 spelling
#   (`c.bump!`, `assert (a < b)`), which the formatter prints back in the 3.x one
#   until batch 6 teaches it the 4.0 form.
# - The 4.0-spelled fixtures of #506 and #507 (`and`/`or`/`not`, bare lambdas):
#   `crates/voltaic-cli/tests/migrate4/{words,lambda}/`, whose pages are the rewrites'
#   exact input and output, `crates/voltaic-parser/tests/both_spellings/`, and
#   `run/{not_precedence,bare_lambda_positions}` and `check/or_pattern_binder`. The
#   formatter still prints 3.x until batch 6 (doc 138 §3.4), and would respell them
#   back; batch 6 removes this entry when it prints the 4.0 canonical form.
# - `crates/voltaic-cli/tests/run/record_{labelled,patterns}.vlt.md` and the
#   `.migrated` pages under `crates/voltaic-cli/tests/migrate4/{record,unit_tail}/`
#   (#515, #508): they are written in the 4.0 spelling, labelled constructions,
#   which the formatter still prints braced until batch 6 teaches it the 4.0
#   canonical form (doc 138 §3.4).
# - Batch 4's 4.0-spelled fixtures (#512, #514, #518, #519, #521): dotted paths
#   (`crates/voltaic-cli/tests/migrate4/dotted/`, `check/dotted_column`,
#   `run/dotted_paths`, `crates/voltaic-driver/tests/implicit_marks/marks`,
#   `crates/voltaic-lsp/tests/navigate/dotted`), bare lambdas and `!` calls in the
#   `run/move_*` and `run/mut_inferred_*` cases, and `run/const_value`'s
#   module-scope value written without `const`, as is the `.migrated` page under
#   `crates/voltaic-cli/tests/migrate4/const/`. The formatter respells each back
#   to 3.x (and prints `Counter.start` as `Counter.Counter::start`) until batch 6.
# - Batch 5 A's fixtures for #511: `run/assign_*`, `lint/typo_binding*`,
#   `check/assign_inner_type` and `examples/scope` are written in the 4.0
#   spelling, where `=` assigns a place and a member's field, which the formatter
#   prints back as `:=` (and refuses with VLT0302 in a member) until batch 6;
#   `crates/voltaic-cli/tests/migrate4/{shadow_inner,reassign,reassign_same_depth}/`
#   are the rewrites' exact inputs and outputs, as the other `shadow_*` pages are.
# - Batch 5 C's (#524, #526): `run/handler_do`, whose `do h` the formatter prints as
#   `with h`, as it does in `migrate4/with/both.migrated`; and the `.migrated` page under
#   `migrate4/continue/`, whose `| _ =` row holding a ladder the formatter flattens into
#   the outer ladder. Both until batch 6.
# - Batch 5 B's (#522, #523, #525): the `run/` cases for the 4.0 declaration
#   spellings (class blocks under a type, `from`, arrows, const synthesis), which
#   the formatter prints back as `instance`, `errors` and `newtype`; and the
#   `migrate4/{newtype,headers,given,arrow_type}/` pages, the rewrites' exact
#   inputs and outputs. Until batch 6.
EXCLUDE='^(crates/voltaic-cli/tests/migrate/v2|crates/voltaic-cli/tests/fmt_literate|crates/voltaic-driver/tests/literate|crates/voltaic-lsp/tests/literate|crates/voltaic-cli/tests/ui|crates/voltaic-cli/tests/hash|tests/unreachable|tests/probes|crates/voltaic-lexer/tests/macro_body|crates/voltaic-fmt/tests/fmt|crates/voltaic-mcp/tests/fixtures|crates/voltaic-seed/tests/fixtures)/|^docs/canonical/variants\.vlt$|^examples/lexical\.vlt$|^crates/voltaic-cli/tests/check/(syntax|column_in_line)\.vlt$|^crates/voltaic-cli/tests/check/literate\.vlt\.md$|^crates/voltaic-lsp/tests/navigate/shapes\.vlt(\.md)?$|^tests/skeleton/shapes\.vlt$|^crates/voltaic-cli/tests/run/(dot_chain_lines|or_pattern|short_lambdas|leading_dot_list_argument)\.vlt$|^crates/voltaic-cli/tests/migrate/(attributes|generation_one|data_old|unformatted|export_pub|interpolation|retired|retired_else|retired_try|composition|unspellable|ladder_pipe|multi_pipe|compound|pipeline|type_arguments|assoc_generic|retired_self|retired_self_triple|do_block|mixed_hole|mixed_brace|mixed_literal)\.vlt$|^crates/voltaic-cli/tests/migrate/(headers|it|it_capture|it_pub|members[a-z_]*|receivers[a-z_]*|simplify)(\.migrated|\.simplified)?\.vlt$|^crates/voltaic-lattice/tests/modes/(record_fields|statement_forms)\.vlt|^crates/voltaic-cli/tests/(unread_callee/vlt/|lint/prefix_after_callee\.vlt)|^crates/voltaic-cli/tests/migrate4/shadow_[a-z]+(\.migrated)?\.vlt\.md$|^crates/voltaic-cli/tests/migrate4/(macro_call|bang_call)/[a-z_]+\.migrated\.vlt\.md$|^crates/voltaic-cli/tests/run/bang_call\.vlt\.md$|^crates/voltaic-cli/tests/migrate4/(words|lambda)/|^crates/voltaic-parser/tests/both_spellings/|^crates/voltaic-cli/tests/run/(not_precedence|bare_lambda_positions)\.vlt\.md$|^crates/voltaic-cli/tests/check/or_pattern_binder\.vlt\.md$|^crates/voltaic-cli/tests/run/record_(labelled|patterns)\.vlt\.md$|^crates/voltaic-cli/tests/migrate4/(record|unit_tail)/[a-z_]+\.migrated\.vlt\.md$|^crates/voltaic-cli/tests/migrate4/dotted/|^crates/voltaic-cli/tests/migrate4/const/[a-z_]+\.migrated\.vlt\.md$|^crates/voltaic-cli/tests/check/dotted_column\.vlt\.md$|^crates/voltaic-cli/tests/run/(const_value|dotted_paths|move_adaptor|move_not_needed|move_owned_capture|move_returned|move_thread|mut_inferred_borrow|mut_inferred_closure|mut_inferred_parameter)\.vlt\.md$|^crates/voltaic-driver/tests/implicit_marks/marks\.vlt\.md$|^crates/voltaic-lsp/tests/navigate/dotted\.vlt\.md$|^crates/voltaic-cli/tests/migrate4/(shadow_inner|reassign|reassign_same_depth)/|^crates/voltaic-cli/tests/run/assign_[a-z_]+\.vlt\.md$|^crates/voltaic-cli/tests/lint/typo_binding[a-z_]*\.vlt\.md$|^crates/voltaic-cli/tests/check/assign_inner_type\.vlt\.md$|^examples/scope\.vlt\.md$|^crates/voltaic-cli/tests/run/handler_do\.vlt\.md$|^crates/voltaic-cli/tests/migrate4/(with|continue)/[a-z_]+\.migrated\.vlt\.md$|^crates/voltaic-cli/tests/run/(arrow_positions|class_block_constrained|class_block_foreign|class_block_multi|const_generic_synthesis|error_from|self_block_attribute)\.vlt\.md$|^crates/voltaic-cli/tests/migrate4/(newtype|headers|given|arrow_type)/'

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
