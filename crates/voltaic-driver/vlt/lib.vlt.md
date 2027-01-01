# The driver

`voltaic-driver` is everything between the parser and the emitter, and everything
around them: it analyses a parsed program, drives a build over a file, a directory or a
tree, runs rustc and maps its messages back, and holds the source-level tools that
`voltaic migrate`, `voltaic hash` and the type providers are made of. The CLI, the
language server and the MCP server all call it and none of them calls the parser or the
emitter directly. [doc 88, Voltaic 2 Blueprint](<../../../docs/88 - Voltaic 2 Blueprint.md>) places the crate in the pipeline.

The modules fall into groups:

- **Analysis.** [`annotate`](annotate.vlt.md) is the pipeline. [`visit`](visit.vlt.md)
  is the one traversal every rewriting pass shares; each pass is a module that supplies
  a hook for it.
- **Building.** [`compile_dir`](compile_dir.vlt.md), [`compile_tree`](compile_tree.vlt.md)
  and [`cache`](cache.vlt.md).
- **Checking.** [`check`](check.vlt.md), [`skip`](skip.vlt.md), [`remap`](remap.vlt.md),
  [`lint`](lint.vlt.md) and [`judge`](judge.vlt.md).
- **Across files.** [`resolve`](resolve.vlt.md), [`dependency`](dependency.vlt.md),
  [`publish`](publish.vlt.md), [`interface`](interface.vlt.md), [`names`](names.vlt.md)
  and [`certificate`](certificate.vlt.md).
- **Tools.** [`migrate`](migrate.vlt.md) with [`classify`](classify.vlt.md) and
  [`respell`](respell.vlt.md), [`hash`](hash.vlt.md), [`provide`](provide.vlt.md),
  [`kani`](kani.vlt.md) and [`python`](python.vlt.md).

The file declares the modules and re-exports the crate's public names.

```voltaic
module cache
module certificate
module check
module capture
module classify
module colourless
module compile_dir
module compile_tree
module const_eval
module conversion
module culled
module python
module annotate
module dependency
module dotted
module applied
module arrow
module assertion
module discharge
module edition
module effect
module fold
module prefix_argument
module hash_hole
module unread
module units
module implemented
module awaited
module attach
module borrow
module mutable
module broadcast
module judge
module json_schema
module kani
module migration
module provide
module schema
module ladder
module lazy
module legacy
module linear
module lint
module macro_names
module literate
module alpha
module hash
module interface
module skip
module packages
module lowering
module names
module nested
module open_record
module parallel
module members
module hoisted
module migrate
module migrate4
module mode_help
module parameter
module publish
module ranged
module realign
module refine
module remap
module resolve
module respell
module respell_loop
module retired
module resumable
module resumable_machine
module stepping
module scope
module sibling
module typestate
module typed_hole
module specialise
module specialise_sites
module suspend
module unchain
module unheader
module unit_row
module unite
module unpublished
module verifiable
module via
module visit
module wrapped

pub import annotate.{Analysis, Unresolved, analyse, analyse_at, analyse_with, annotate, refusals, settle_members, settle_members_at, sidecar_report}
pub import borrow.implicit_marks
pub import cache.{CacheReporter, Fingerprint, Silent}
pub import certificate.{CERTIFICATE_FORMAT, Certificate, Certified, certificate_key, certificate_text, certify, read_certificate, whole_file}
pub import check.{CARGO_CHECK_VARIABLE, CheckOutcome, Provisional, RustcPass, cargo_project, check, check_skipping, confirmed, diagnose, is_provisional, provisional, rustc_path, standing}
pub import classify.{COMPOSITION, Class, Finding, KEPT_AS_WRITTEN, Marker, Tally, Verdict, classify, classify_code, code_only, markers}
pub import compile_dir.{Compiled, compile_dir, compile_dir_with, compile_included_with}
pub import compile_tree.{Artifact, Emitted, GEN_CACHE_VARIABLE, GenCache, compile_tree, differs, emit_file, emit_file_beside, emit_file_cached, emit_file_with, gen_cache_dir, map_beside, orphan_sidecars, orphans, prune, vlt_tree, write_changed}
pub import dependency.{Locked, NamedCrates, RUSTDOC_FORMAT, dependency_signatures, imported_paths, local_text, lock_root, locked_packages, sig_file, sigs_dir, std_sig_files, target_dir, type_variables_of}
pub import discharge.{Edits, propagation_edits}
pub import edition.{crate_edition, edition_key, manifest_edition, metadata_edition, parse_at, parse_at_accepting}
pub import fold.fold_dollars
pub import hash.{DefinitionHash, HASH_TAG, Normalised, definition_spans, hash_file, hash_files, hash_sidecar_path, hash_sidecar_text, hash_source, normalise, normalise_at}
pub import hoisted.bounds_hoisted
pub import interface.{complete_interface, interface_hashes, interface_paths, interface_refusals, interface_text, interface_warnings}
pub import json_schema.{json_builtin, read_json_schema}
pub import judge.{judge, judgements}
pub import kani.{KANI_BOUND, kani}
pub import lazy.{Laziness, laziness}
pub import legacy.legacy_interpolation
pub import lint.{lint, propagation_refusals}
pub import literate.{code_blocks, is_literate, is_sidecar, is_voltaic, literate_twin, replace_suffix, sidecar_stem, source_stem, translate, voltaic_text}
pub import lowering.{Access, Lowering, Oracle, Pure, erase, oracles}
pub import members.{Moved, members, members_among}
pub import migrate4.async_inferred.ASYNC_INFERRED
pub import migrate4.borrow.BORROW
pub import migrate4.const_inferred.CONST_INFERRED
pub import migrate4.continue_guard.CONTINUE_GUARD
pub import migrate4.hatch.HATCH
pub import migrate4.lambda.LAMBDA
pub import migrate4.moving.MOVE
pub import migrate4.mutable.MUT
pub import migrate4.operator_call.OPERATOR_CALL
pub import migrate4.over_assign.OVER_ASSIGN
pub import migrate4.page.{Difference, GateShape, Hunk, Outcome, Reads, Refusal, Rewrite, Rewritten, Stopped, fixpoint, hunks, ledger_of, ledger_path, migrate_after, migrate_text, prose_of, selected, shaped, shaped_rust, spliced, step, write_ledger}
pub import migrate4.propagate.PROPAGATE
pub import migrate4.return_tail.RETURN_TAIL
pub import migrate4.synonym_inlined.SYNONYM_INLINED
pub import migrate4.with_do.WITH_DO
pub import migrate4.words.WORDS
pub import migrate4.{DEFAULT_PASS, OUTSIDE_THE_PASS}
pub import migrate.{Gate, Side, alpha_identical, alpha_renamed, apply, compare, compare_with, first_difference, gate, gate_alpha, gate_recorded, gate_recorded_with, gate_with, item_set, named_difference, normalised, transpile, transpile_admitting, transpiled, transpiled_admitting}
pub import packages.{PACKAGES_FORMAT, crate_interfaces, crate_vlt_dir, package_dirs, packages_cache, refresh_packages}
pub import parallel.{PAR_HINT_HELP, PAR_HINT_MESSAGE, par_hint_diagnostics, par_hints}
pub import provide.{Provision, is_schema, module_listing, provide, provided_by, provided_paths, provision_of, watched_by}
pub import publish.{Imported, import_templates, inject, published_source, sidecar_text}
pub import python.exported_names
pub import realign.realign
pub import refine.{CACHE_VARIABLE, Queries, RULE_METHOD, RULE_PARAMETER, Refined, Use, cache_dir, refine, refine_in}
pub import remap.{RustcMessage, remap, remap_file}
pub import resolve.{publishes_sidecars, upstream, upstream_requirements, upstream_sidecars, workspace_above}
pub import respell.{relowered, respell}
pub import schema.{Column, Enumeration, Schema, SchemaError, Table, parse_schema}
pub import scope.{ShadowReading, field_reads, field_shadows, reassign, typo_bindings}
pub import sibling.resettled
pub import skip.{NO_SKIP_VARIABLE, SKIP_ENVIRONMENT, SKIP_STORE_VARIABLE, Skip, is_recorded, record, rust_tokens, skip_key, skip_store}
pub import specialise.specialise
pub import unheader.{Header, Kept, Spread, headers, unheader}
pub import unread.unread_listing
pub import verifiable.{Flavour, verifiable}
pub import visit.{Pass, apply_pass, descend, rewrite_expr, rewrite_program}
```
