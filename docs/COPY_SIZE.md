# Specialised copies: code size

**What per-constructor specialisation costs in generated Rust.** Doc 103
§3.3 copies a template once per constructor it is called at, and §3.4 erases
the template. §10.2 shows a copy costs nothing at run time over the helper
written by hand; this is what it costs in text, once per constructor.

**Generated.** Measured by `crates/voltaic-cli/tests/copy_size.rs` over every
fixture under `crates/voltaic-cli/tests/run/` and `tests/laws/` that declares a
template, and compared in the gate. Rewrite it with:

```bash
VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test copy_size
```

**Informational: no threshold is gated.** A change that grows or multiplies
the copies fails the comparison and reaches review as a diff to these tables,
which is the decision a size budget would otherwise have to make in advance.
Machine code is not measured here: `benchmarks/pairs/specialised_try` gates
that a copy's optimised IR equals its hand-written twin (doc 103 §10.2).

A template's `.vlt` lines are its signature and clauses, without blank or
comment lines. A copy's `.rs` lines and bytes are its item in `voltaic build`'s
output, from `fn` to its closing brace. Expansion is the copies' `.rs` lines
over the template's `.vlt` lines. A closure-form copy is one `.and_then` chain,
often on one line, where statement form writes one line per row: bytes are
the steadier measure. Fixture paths are relative to `crates/voltaic-cli/`.

## Totals

46 templates, 206 lines of Voltaic, produce 54 copies: 252 lines and 8029 bytes of Rust (1.2×)

## Per template

| Fixture | Template | `.vlt` lines | Copies | `.rs` lines | `.rs` bytes | Expansion |
|---|---|---:|---:|---:|---:|---:|
| `tests/laws/option_closure.vlt.md` | `left_bound` | 4 | 1 | 3 | 118 | 0.8× |
| `tests/laws/option_closure.vlt.md` | `left_applied` | 2 | 1 | 3 | 93 | 1.5× |
| `tests/laws/option_closure.vlt.md` | `right_bound` | 4 | 1 | 3 | 94 | 0.8× |
| `tests/laws/option_closure.vlt.md` | `assoc_nested` | 6 | 1 | 3 | 176 | 0.5× |
| `tests/laws/option_closure.vlt.md` | `assoc_flat` | 5 | 1 | 3 | 174 | 0.6× |
| `tests/laws/option_statement.vlt.md` | `left_bound` | 4 | 1 | 4 | 113 | 1.0× |
| `tests/laws/option_statement.vlt.md` | `left_applied` | 2 | 1 | 3 | 93 | 1.5× |
| `tests/laws/option_statement.vlt.md` | `right_bound` | 4 | 1 | 4 | 89 | 1.0× |
| `tests/laws/option_statement.vlt.md` | `assoc_nested` | 6 | 1 | 7 | 193 | 1.2× |
| `tests/laws/option_statement.vlt.md` | `assoc_flat` | 5 | 1 | 5 | 164 | 1.0× |
| `tests/laws/result_closure.vlt.md` | `left_bound` | 4 | 1 | 3 | 125 | 0.8× |
| `tests/laws/result_closure.vlt.md` | `left_applied` | 2 | 1 | 3 | 102 | 1.5× |
| `tests/laws/result_closure.vlt.md` | `right_bound` | 4 | 1 | 3 | 101 | 0.8× |
| `tests/laws/result_closure.vlt.md` | `assoc_nested` | 6 | 1 | 3 | 191 | 0.5× |
| `tests/laws/result_closure.vlt.md` | `assoc_flat` | 5 | 1 | 3 | 189 | 0.6× |
| `tests/laws/result_statement.vlt.md` | `left_bound` | 4 | 1 | 4 | 120 | 1.0× |
| `tests/laws/result_statement.vlt.md` | `left_applied` | 2 | 1 | 3 | 102 | 1.5× |
| `tests/laws/result_statement.vlt.md` | `right_bound` | 4 | 1 | 4 | 96 | 1.0× |
| `tests/laws/result_statement.vlt.md` | `assoc_nested` | 6 | 1 | 7 | 208 | 1.2× |
| `tests/laws/result_statement.vlt.md` | `assoc_flat` | 5 | 1 | 5 | 179 | 1.0× |
| `tests/run/erased_comments.vlt` | `both` | 5 | 1 | 5 | 130 | 1.0× |
| `tests/run/future_instance.vlt.md` | `both` | 5 | 0 | 0 | 0 | — |
| `tests/run/iterator_instance.vlt.md` | `flatten` | 4 | 1 | 3 | 143 | 0.8× |
| `tests/run/parameter_reader_writer.vlt.md` | `unit` | 2 | 1 | 3 | 69 | 1.5× |
| `tests/run/prelude_monad.vlt.md` | `both` | 5 | 2 | 10 | 270 | 2.0× |
| `tests/run/prelude_own_instance.vlt.md` | `both` | 5 | 2 | 8 | 280 | 1.6× |
| `tests/run/specialised_bifunctor.vlt.md` | `widened` | 2 | 2 | 6 | 283 | 3.0× |
| `tests/run/specialised_bifunctor.vlt.md` | `twice` | 2 | 1 | 3 | 102 | 1.5× |
| `tests/run/specialised_bifunctor.vlt.md` | `bimap` | 5 | 2 | 13 | 517 | 2.6× |
| `tests/run/specialised_closure.vlt.md` | `both` | 5 | 1 | 3 | 140 | 0.6× |
| `tests/run/specialised_comprehension_draw.vlt.md` | `both` | 5 | 1 | 5 | 130 | 1.0× |
| `tests/run/specialised_named_function.vlt.md` | `left_bound` | 4 | 1 | 3 | 118 | 0.8× |
| `tests/run/specialised_named_function.vlt.md` | `once` | 2 | 1 | 3 | 98 | 1.5× |
| `tests/run/specialised_open_element.vlt.md` | `both` | 5 | 2 | 10 | 270 | 2.0× |
| `tests/run/specialised_option.vlt.md` | `both` | 5 | 1 | 5 | 130 | 1.0× |
| `tests/run/specialised_result.vlt.md` | `both` | 5 | 1 | 5 | 140 | 1.0× |
| `tests/run/specialised_result_ref.vlt.md` | `both` | 5 | 1 | 5 | 140 | 1.0× |
| `tests/run/specialised_sites.vlt.md` | `both` | 5 | 1 | 5 | 130 | 1.0× |
| `tests/run/specialised_sites.vlt.md` | `kept` | 5 | 1 | 5 | 120 | 1.0× |
| `tests/run/specialised_two_constructors.vlt.md` | `zipped` | 10 | 2 | 24 | 617 | 2.4× |
| `tests/run/specialised_untyped_args.vlt.md` | `both` | 5 | 1 | 5 | 140 | 1.0× |
| `tests/run/statement_bare_row.vlt.md` | `gate` | 5 | 2 | 8 | 248 | 1.6× |
| `tests/run/statement_explicit_bind.vlt.md` | `again` | 2 | 1 | 3 | 101 | 1.5× |
| `tests/run/statement_loop_row.vlt.md` | `gate` | 6 | 2 | 12 | 306 | 2.0× |
| `tests/run/statement_multi_clause.vlt.md` | `paired` | 8 | 2 | 19 | 557 | 2.4× |
| `tests/run/template_positions.vlt.md` | `both` | 5 | 1 | 5 | 130 | 1.0× |

## Per copy

In the order the tables above list the templates.

| Fixture | Template | Copy | `.rs` lines | `.rs` bytes |
|---|---|---|---:|---:|
| `tests/laws/option_closure.vlt.md` | `left_bound` | `__vlt_left_bound_option` | 3 | 118 |
| `tests/laws/option_closure.vlt.md` | `left_applied` | `__vlt_left_applied_option` | 3 | 93 |
| `tests/laws/option_closure.vlt.md` | `right_bound` | `__vlt_right_bound_option` | 3 | 94 |
| `tests/laws/option_closure.vlt.md` | `assoc_nested` | `__vlt_assoc_nested_option` | 3 | 176 |
| `tests/laws/option_closure.vlt.md` | `assoc_flat` | `__vlt_assoc_flat_option` | 3 | 174 |
| `tests/laws/option_statement.vlt.md` | `left_bound` | `__vlt_left_bound_option` | 4 | 113 |
| `tests/laws/option_statement.vlt.md` | `left_applied` | `__vlt_left_applied_option` | 3 | 93 |
| `tests/laws/option_statement.vlt.md` | `right_bound` | `__vlt_right_bound_option` | 4 | 89 |
| `tests/laws/option_statement.vlt.md` | `assoc_nested` | `__vlt_assoc_nested_option` | 7 | 193 |
| `tests/laws/option_statement.vlt.md` | `assoc_flat` | `__vlt_assoc_flat_option` | 5 | 164 |
| `tests/laws/result_closure.vlt.md` | `left_bound` | `__vlt_left_bound_result` | 3 | 125 |
| `tests/laws/result_closure.vlt.md` | `left_applied` | `__vlt_left_applied_result` | 3 | 102 |
| `tests/laws/result_closure.vlt.md` | `right_bound` | `__vlt_right_bound_result` | 3 | 101 |
| `tests/laws/result_closure.vlt.md` | `assoc_nested` | `__vlt_assoc_nested_result` | 3 | 191 |
| `tests/laws/result_closure.vlt.md` | `assoc_flat` | `__vlt_assoc_flat_result` | 3 | 189 |
| `tests/laws/result_statement.vlt.md` | `left_bound` | `__vlt_left_bound_result` | 4 | 120 |
| `tests/laws/result_statement.vlt.md` | `left_applied` | `__vlt_left_applied_result` | 3 | 102 |
| `tests/laws/result_statement.vlt.md` | `right_bound` | `__vlt_right_bound_result` | 4 | 96 |
| `tests/laws/result_statement.vlt.md` | `assoc_nested` | `__vlt_assoc_nested_result` | 7 | 208 |
| `tests/laws/result_statement.vlt.md` | `assoc_flat` | `__vlt_assoc_flat_result` | 5 | 179 |
| `tests/run/erased_comments.vlt` | `both` | `__vlt_both_option` | 5 | 130 |
| `tests/run/iterator_instance.vlt.md` | `flatten` | `__vlt_flatten_iterator` | 3 | 143 |
| `tests/run/parameter_reader_writer.vlt.md` | `unit` | `__vlt_unit_writer` | 3 | 69 |
| `tests/run/prelude_monad.vlt.md` | `both` | `__vlt_both_option` | 5 | 130 |
| `tests/run/prelude_monad.vlt.md` | `both` | `__vlt_both_result` | 5 | 140 |
| `tests/run/prelude_own_instance.vlt.md` | `both` | `__vlt_both_option` | 3 | 140 |
| `tests/run/prelude_own_instance.vlt.md` | `both` | `__vlt_both_result` | 5 | 140 |
| `tests/run/specialised_bifunctor.vlt.md` | `widened` | `__vlt_widened_result` | 3 | 137 |
| `tests/run/specialised_bifunctor.vlt.md` | `widened` | `__vlt_widened_tagged` | 3 | 146 |
| `tests/run/specialised_bifunctor.vlt.md` | `twice` | `__vlt_twice_tagged` | 3 | 102 |
| `tests/run/specialised_bifunctor.vlt.md` | `bimap` | `__vlt_bimap_result` | 6 | 229 |
| `tests/run/specialised_bifunctor.vlt.md` | `bimap` | `__vlt_bimap_tagged` | 7 | 288 |
| `tests/run/specialised_closure.vlt.md` | `both` | `__vlt_both_option` | 3 | 140 |
| `tests/run/specialised_comprehension_draw.vlt.md` | `both` | `__vlt_both_option` | 5 | 130 |
| `tests/run/specialised_named_function.vlt.md` | `left_bound` | `__vlt_left_bound_option` | 3 | 118 |
| `tests/run/specialised_named_function.vlt.md` | `once` | `__vlt_once_result` | 3 | 98 |
| `tests/run/specialised_open_element.vlt.md` | `both` | `__vlt_both_option` | 5 | 130 |
| `tests/run/specialised_open_element.vlt.md` | `both` | `__vlt_both_result` | 5 | 140 |
| `tests/run/specialised_option.vlt.md` | `both` | `__vlt_both_option` | 5 | 130 |
| `tests/run/specialised_result.vlt.md` | `both` | `__vlt_both_result` | 5 | 140 |
| `tests/run/specialised_result_ref.vlt.md` | `both` | `__vlt_both_result` | 5 | 140 |
| `tests/run/specialised_sites.vlt.md` | `both` | `__vlt_both_option` | 5 | 130 |
| `tests/run/specialised_sites.vlt.md` | `kept` | `__vlt_kept_option` | 5 | 120 |
| `tests/run/specialised_two_constructors.vlt.md` | `zipped` | `__vlt_zipped_option_result` | 12 | 307 |
| `tests/run/specialised_two_constructors.vlt.md` | `zipped` | `__vlt_zipped_result_option` | 12 | 310 |
| `tests/run/specialised_untyped_args.vlt.md` | `both` | `__vlt_both_result` | 5 | 140 |
| `tests/run/statement_bare_row.vlt.md` | `gate` | `__vlt_gate_result` | 5 | 120 |
| `tests/run/statement_bare_row.vlt.md` | `gate` | `__vlt_gate_option` | 3 | 128 |
| `tests/run/statement_explicit_bind.vlt.md` | `again` | `__vlt_again_option` | 3 | 101 |
| `tests/run/statement_loop_row.vlt.md` | `gate` | `__vlt_gate_result` | 7 | 150 |
| `tests/run/statement_loop_row.vlt.md` | `gate` | `__vlt_gate_option` | 5 | 156 |
| `tests/run/statement_multi_clause.vlt.md` | `paired` | `__vlt_paired_result` | 13 | 310 |
| `tests/run/statement_multi_clause.vlt.md` | `paired` | `__vlt_paired_option` | 6 | 247 |
| `tests/run/template_positions.vlt.md` | `both` | `__vlt_both_option` | 5 | 130 |

## Open records

Each function over an open record (#143) and the lowering it got. A `trait`
function is one generic over a generated field-access trait, counted as the
function, the trait and one impl per record; a trait two functions share is
counted for each. A `copies` function moves a field out of a record it owns,
and is counted as its copies, one per record.

| Fixture | Function | `.vlt` lines | Lowering | Items | `.rs` lines | `.rs` bytes | Expansion |
|---|---|---:|---|---:|---:|---:|---:|
| `tests/run/open_record_lowerings.vlt.md` | `tally` | 2 | trait | 4 | 28 | 585 | 14.0× |
| `tests/run/open_record_lowerings.vlt.md` | `title_of` | 2 | copies | 2 | 6 | 126 | 3.0× |

## Specialised structs

Each data type over a type constructor (#136, doc 115 §5) and the structs it
became, one per wrapper it is used at, named by joining the two names. A
struct's `.rs` lines and bytes are its item, from `struct` to its closing
brace, without the derive above it; the data's `.vlt` lines are its header
and its fields.

| Fixture | Data | `.vlt` lines | Structs | `.rs` lines | `.rs` bytes | Expansion |
|---|---|---:|---|---:|---:|---:|
| `tests/run/wrapped_data_pattern.vlt.md` | `User` | 3 | `UserOption`, `UserVec` | 8 | 141 | 2.7× |
| `tests/run/wrapped_data_positions.vlt.md` | `Row` | 3 | `RowVec`, `RowOption` | 8 | 124 | 2.7× |
| `tests/run/wrapped_data_positions.vlt.md` | `Pair` | 3 | `PairTwice` | 4 | 62 | 1.3× |
