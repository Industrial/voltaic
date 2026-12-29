//! `voltaic migrate`, plan 103 leaf 8 (Industrial/voltaic#35).
//!
//! The subcommand is what a user runs over their own tree, so these tests run
//! the binary over scratch copies of the fixtures in `tests/migrate/` and look
//! at the files afterwards. A pure test cannot observe a write that did not
//! happen, which is the property that matters most here: a refused file is left
//! exactly as it was. A 2.0 or 0.x file's 4.0 rewrites now run in the same run as
//! its 3.0 pass (#513); a test of the 3.0 pass alone stops them with
//! `--only inner_shadow_rename`, the rename the 3.0 pass always ran after it.
//!
//! - `pipeline.vlt` is a Voltaic 1 file whose only change is `|>`; its expected
//!   migration is `pipeline.migrated.vlt`, byte for byte.
//! - `do_block.vlt` holds a `do` block, which 3.0 kept, beside a retired `export`:
//!   the block is no reason to refuse the file (Industrial/voltaic#632).
//! - `mixed_hole.vlt`, `mixed_brace.vlt` and `mixed_literal.vlt` are 2.0 files whose
//!   strings follow the old rules and which hold another retired spelling, each
//!   beside the Rust a 2.0 build recorded; the default pass respells both (#632).
//! - `unformatted.vlt` is not in `voltaic fmt`'s canonical form: formatting
//!   sorts its imports, which reorders the generated `use` lines. It is the one
//!   fixture here `vlt-fmt.sh` excludes, because being unformatted is its point.
//! - `retired.vlt` uses six spellings row 99 deleted, beside `retired.vrs`, the
//!   Rust a generation-1 build would have recorded; `retired.migrated.vlt` is its
//!   expected migration. `vlt-fmt.sh` excludes `retired.vlt`: it does not parse.
//! - `unspellable.vlt` holds the deleted spellings with no mechanical answer: an
//!   `if` inside an argument, an `if` whose condition spans lines, and a one-arm
//!   `case`. `vlt-fmt.sh` excludes it for the same reason.

use std::path::{Path, PathBuf};
use std::process::{Command, Output};

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/migrate")
    .join(name)
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

/// A fresh scratch directory holding copies of the named fixtures, each under
/// the name given beside it.
fn scratch(tag: &str, files: &[(&str, &str)]) -> PathBuf {
  let dir = std::env::temp_dir().join(format!("voltaic-migrate-{tag}-{}", std::process::id()));
  std::fs::remove_dir_all(&dir).ok();
  std::fs::create_dir_all(&dir).expect("should create a scratch directory");
  for (from, to) in files {
    std::fs::copy(fixture(from), dir.join(to)).expect("should copy the fixture");
  }
  dir
}

fn voltaic(args: &[&str], dir: &Path) -> Output {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(args)
    .current_dir(dir)
    .output()
    .expect("should run the voltaic binary")
}

fn stdout(out: &Output) -> String {
  String::from_utf8_lossy(&out.stdout).to_string()
}

#[test]
fn an_auto_file_is_rewritten_to_the_expected_migration() {
  let dir = scratch("auto", &[("pipeline.vlt", "pipeline.vlt")]);
  let out = voltaic(
    &["migrate", "--only", "inner_shadow_rename", "pipeline.vlt"],
    &dir,
  );
  assert!(
    out.status.success(),
    "{}{}",
    stdout(&out),
    String::from_utf8_lossy(&out.stderr)
  );
  assert_eq!(
    read(&dir.join("pipeline.vlt")),
    read(&fixture("pipeline.migrated.vlt"))
  );
  assert!(
    stdout(&out).contains("1 written, 0 refused"),
    "{}",
    stdout(&out)
  );
}

/// A 3.x file now takes the 4.0 default pass (doc 142 §2.4), whose token
/// rewrites respell it on purpose; `--until shadow_rename` stops before them,
/// so this still asks only whether the 2 → 3 passes leave their output alone.
#[test]
fn a_migrated_file_migrates_to_itself() {
  let dir = scratch("again", &[("pipeline.migrated.vlt", "pipeline.vlt")]);
  let out = voltaic(
    &["migrate", "--until", "shadow_rename", "pipeline.vlt"],
    &dir,
  );
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&dir.join("pipeline.vlt")),
    read(&fixture("pipeline.migrated.vlt"))
  );
  assert!(
    stdout(&out).contains("0 written, 0 refused"),
    "{}",
    stdout(&out)
  );
}

/// #632: `do` is valid 3.0, so a file that holds one is not `manual`. Its retired
/// `export` is respelled, the block is kept as written, and the gate compares the
/// result with the recorded Rust as it does for any other file.
#[test]
fn a_file_with_a_do_block_migrates_its_other_spellings() {
  let dir = scratch(
    "do_block",
    &[
      ("do_block.vlt", "do_block.vlt"),
      ("do_block.vrs", "do_block.vrs"),
    ],
  );
  let out = voltaic(
    &["migrate", "--only", "inner_shadow_rename", "do_block.vlt"],
    &dir,
  );
  let shown = stdout(&out);
  assert!(out.status.success(), "{shown}");
  assert!(shown.contains("do_block.vlt: auto"), "{shown}");
  assert!(!shown.contains("manual:"), "{shown}");
  assert_eq!(
    read(&dir.join("do_block.vlt")),
    read(&fixture("do_block.migrated.vlt"))
  );
}

/// #632: a 2.0 file with an old hole (or a literal brace) and another retired
/// spelling was refused by both passes. The default pass now tries the file as
/// written and, when the gate refuses that, with its strings read by the 2.0
/// rules; the gate against the recorded Rust decides, so nothing unproven is written.
#[test]
fn a_file_with_old_strings_and_another_retired_spelling_migrates_in_the_default_pass() {
  let cases = [
    (
      "mixed_hole",
      "mixed_hole.vlt",
      "mixed_hole.vrs",
      "mixed_hole.migrated.vlt",
    ),
    (
      "mixed_brace",
      "mixed_brace.vlt",
      "mixed_brace.vrs",
      "mixed_brace.migrated.vlt",
    ),
    (
      "mixed_literal",
      "mixed_literal.vlt",
      "mixed_literal.vrs",
      "mixed_literal.migrated.vlt",
    ),
  ];
  for (name, source, record, migrated) in cases {
    let dir = scratch(name, &[(source, source), (record, record)]);
    let out = voltaic(&["migrate", "--only", "inner_shadow_rename", source], &dir);
    assert!(out.status.success(), "{name}: {}", stdout(&out));
    assert!(
      stdout(&out).contains("1 written, 0 refused"),
      "{name}: {}",
      stdout(&out)
    );
    assert_eq!(read(&dir.join(source)), read(&fixture(migrated)), "{name}");
    let built = voltaic(&["build", source], &dir);
    assert!(built.status.success(), "{name}: {}", stdout(&built));
    assert_eq!(
      read(&dir.join(record)),
      read(&fixture(record)),
      "{name}: the migrated file builds to the recorded Rust"
    );
  }
}

/// The same under `--strict`: the string reading is chosen by the gate, not by
/// the leniency of the comparison.
#[test]
fn the_string_reading_is_chosen_under_strict_as_well() {
  let dir = scratch(
    "mixed_strict",
    &[
      ("mixed_literal.vlt", "mixed_literal.vlt"),
      ("mixed_literal.vrs", "mixed_literal.vrs"),
    ],
  );
  let out = voltaic(
    &[
      "migrate",
      "--only",
      "inner_shadow_rename",
      "--strict",
      "mixed_literal.vlt",
    ],
    &dir,
  );
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&dir.join("mixed_literal.vlt")),
    read(&fixture("mixed_literal.migrated.vlt"))
  );
}

/// The safety property is the gate's, and it is kept: when neither reading of the
/// strings generates the recorded Rust, the file is refused under both and left
/// untouched. Here the record beside the file is another program's.
#[test]
fn a_file_neither_string_reading_proves_is_refused_and_left_untouched() {
  let dir = scratch(
    "mixed_refused",
    &[
      ("mixed_hole.vlt", "mixed_hole.vlt"),
      ("export_pub.vrs", "mixed_hole.vrs"),
    ],
  );
  let out = voltaic(&["migrate", "mixed_hole.vlt"], &dir);
  assert!(!out.status.success());
  let shown = stdout(&out);
  assert!(shown.contains("the generated Rust differs"), "{shown}");
  assert!(shown.contains("read by the 2.0 rules"), "{shown}");
  assert_eq!(
    read(&dir.join("mixed_hole.vlt")),
    read(&fixture("mixed_hole.vlt"))
  );
}

/// `--interpolation` cannot prove such a file by itself, because its result still
/// holds the other retired spelling. It writes nothing, says which pass takes the
/// file, and does not count it as a failure.
#[test]
fn the_interpolation_pass_leaves_a_mixed_file_for_the_default_pass() {
  let dir = scratch(
    "mixed_left",
    &[
      ("mixed_hole.vlt", "mixed_hole.vlt"),
      ("interpolation.vlt", "interpolation.vlt"),
      ("interpolation.vrs", "interpolation.vrs"),
    ],
  );
  let out = voltaic(&["migrate", "--interpolation", "."], &dir);
  let shown = stdout(&out);
  assert!(out.status.success(), "{shown}");
  assert!(
    shown.contains("mixed_hole.vlt: left for the default pass"),
    "{shown}"
  );
  assert!(
    shown.contains("1 rewritten, 1 left for the default pass, 0 refused"),
    "{shown}"
  );
  assert_eq!(
    read(&dir.join("mixed_hole.vlt")),
    read(&fixture("mixed_hole.vlt"))
  );
  assert_eq!(
    read(&dir.join("interpolation.vlt")),
    read(&fixture("interpolation.migrated.vlt"))
  );
}

/// #632: the usage summary names the generations the command moves between and
/// every flag its argument parser reads.
#[test]
fn the_usage_summary_names_one_and_two_to_three_and_every_flag() {
  let out = voltaic(&["migrate"], Path::new(env!("CARGO_MANIFEST_DIR")));
  let shown = String::from_utf8_lossy(&out.stderr).to_string();
  let line = shown
    .lines()
    .find(|line| line.trim_start().starts_with("voltaic migrate"))
    .unwrap_or_else(|| panic!("no migrate line in the usage:\n{shown}"));
  assert!(
    line.contains("rewrite Voltaic 1 (0.x) or Voltaic 2 source as Voltaic 3"),
    "{line}"
  );
  let parser = read(&Path::new(env!("CARGO_MANIFEST_DIR")).join("vlt/migrate_command.vlt.md"));
  let flags: Vec<&str> = parser
    .lines()
    .filter_map(|l| {
      let l = l.trim();
      l.strip_prefix("| arg.as_str () is \"")
        .or_else(|| l.strip_prefix("| arg.as_str! is \""))
    })
    .filter_map(|rest| rest.split('"').next())
    .collect();
  assert!(
    flags.len() >= 13,
    "the argument parser changed shape: {flags:?}"
  );
  for flag in flags {
    assert!(
      line.contains(flag),
      "the usage does not name `{flag}`: {line}"
    );
  }
}

#[test]
fn a_dry_run_classifies_a_tree_and_writes_nothing() {
  let dir = scratch(
    "dry",
    &[
      ("pipeline.vlt", "pipeline.vlt"),
      ("composition.vlt", "composition.vlt"),
    ],
  );
  let out = voltaic(&["migrate", "--dry-run", "."], &dir);
  assert!(
    out.status.success(),
    "a dry run is a report: {}",
    stdout(&out)
  );
  let shown = stdout(&out);
  assert!(
    shown.contains("2 files: 1 auto, 0 review, 1 manual"),
    "{shown}"
  );
  assert!(shown.contains("nothing was written"), "{shown}");
  assert_eq!(
    read(&dir.join("pipeline.vlt")),
    read(&fixture("pipeline.vlt"))
  );
  assert_eq!(
    read(&dir.join("composition.vlt")),
    read(&fixture("composition.vlt"))
  );
}

/// The rewrite prints the canonical form, so a file `voltaic fmt` would change in
/// a way that reaches the Rust cannot pass the gate. Measured on the
/// nixos-dotfiles tools (doc 101 §10.16): 228 of 256 files. The refusal says
/// that formatting is the cause and what to do, rather than quoting a `use` line.
#[test]
fn under_strict_an_unformatted_file_is_refused_with_the_fix() {
  let dir = scratch("unformatted", &[("unformatted.vlt", "unformatted.vlt")]);
  let out = voltaic(&["migrate", "--strict", "unformatted.vlt"], &dir);
  assert!(!out.status.success());
  let shown = stdout(&out);
  assert!(
    shown.contains("not in `voltaic fmt`'s canonical form"),
    "{shown}"
  );
  assert!(shown.contains("run `voltaic fmt` on it"), "{shown}");
  assert_eq!(
    read(&dir.join("unformatted.vlt")),
    read(&fixture("unformatted.vlt"))
  );
}

/// `Vec<i32>` (#313) is respelled by juxtaposition, `Vec i32`.
#[test]
fn angle_bracket_type_arguments_are_respelled_by_juxtaposition() {
  let dir = scratch(
    "type_arguments",
    &[
      ("type_arguments.vlt", "type_arguments.vlt"),
      ("type_arguments.vrs", "type_arguments.vrs"),
    ],
  );
  let out = voltaic(
    &[
      "migrate",
      "--only",
      "inner_shadow_rename",
      "type_arguments.vlt",
    ],
    &dir,
  );
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&dir.join("type_arguments.vlt")),
    read(&fixture("type_arguments.migrated.vlt"))
  );
}

/// `catch` and `??` (#289) are respelled to a parenthesised `else`.
#[test]
fn catch_and_coalesce_are_respelled_against_the_recorded_rust() {
  let dir = scratch(
    "retired_else",
    &[
      ("retired_else.vlt", "retired_else.vlt"),
      ("retired_else.vrs", "retired_else.vrs"),
    ],
  );
  let out = voltaic(
    &[
      "migrate",
      "--only",
      "inner_shadow_rename",
      "retired_else.vlt",
    ],
    &dir,
  );
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&dir.join("retired_else.vlt")),
    read(&fixture("retired_else.migrated.vlt"))
  );
}

/// `try` (#332 PR 3) loses its keyword at a function's tail, where the block's return and the
/// function's are the same return.
#[test]
fn a_function_tail_try_is_respelled_against_the_recorded_rust() {
  let dir = scratch(
    "retired_try",
    &[
      ("retired_try.vlt", "retired_try.vlt"),
      ("retired_try.vrs", "retired_try.vrs"),
    ],
  );
  let out = voltaic(
    &[
      "migrate",
      "--only",
      "inner_shadow_rename",
      "retired_try.vlt",
    ],
    &dir,
  );
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&dir.join("retired_try.vlt")),
    read(&fixture("retired_try.migrated.vlt"))
  );
}

/// `export` (#348) is respelled to `pub`, in all four visibility forms.
#[test]
fn export_is_respelled_to_pub_against_the_recorded_rust() {
  let dir = scratch(
    "export_pub",
    &[
      ("export_pub.vlt", "export_pub.vlt"),
      ("export_pub.vrs", "export_pub.vrs"),
    ],
  );
  let out = voltaic(
    &["migrate", "--only", "inner_shadow_rename", "export_pub.vlt"],
    &dir,
  );
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&dir.join("export_pub.vlt")),
    read(&fixture("export_pub.migrated.vlt"))
  );
}

/// `self` stopped being a keyword (#320): `it` in an equation and a body,
/// `Self` in a signature, and `{self}` in an import stays. The tree still reads
/// the original through `parse_source_accepting_self`, so the gate compares the
/// generated Rust of both sides and no recorded `.vrs` is needed.
#[test]
fn self_is_respelled_to_it_and_self_type_with_the_rust_unchanged() {
  let dir = scratch("retired_self", &[("retired_self.vlt", "retired_self.vlt")]);
  let out = voltaic(
    &[
      "migrate",
      "--only",
      "inner_shadow_rename",
      "retired_self.vlt",
    ],
    &dir,
  );
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&dir.join("retired_self.vlt")),
    read(&fixture("retired_self.migrated.vlt"))
  );
}

/// `#[...]` and `#![...]` (#318) are respelled to `@...` and `@!...`.
#[test]
fn hash_attributes_are_respelled_to_at_against_the_recorded_rust() {
  let dir = scratch(
    "attributes",
    &[
      ("attributes.vlt", "attributes.vlt"),
      ("attributes.vrs", "attributes.vrs"),
    ],
  );
  let out = voltaic(&["migrate", "attributes.vlt"], &dir);
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&dir.join("attributes.vlt")),
    read(&fixture("attributes.migrated.vlt"))
  );
}

/// Row 99 wave 2's deletions, `otherwise`, `guard`, `until`, `while`, `for`, `if` and
/// `case`/`of`. The tree rejects them, so the original side of the gate is the recorded
/// Rust beside the file (owner decision Q1 on #35), and `respell` carries each to
/// its replacement before the file is parsed.
#[test]
fn the_retired_spellings_are_respelled_against_the_recorded_rust() {
  let dir = scratch(
    "retired",
    &[
      ("retired.vlt", "retired.vlt"),
      ("retired.vrs", "retired.vrs"),
    ],
  );
  let out = voltaic(
    &["migrate", "--only", "inner_shadow_rename", "retired.vlt"],
    &dir,
  );
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&dir.join("retired.vlt")),
    read(&fixture("retired.migrated.vlt"))
  );
}

/// A deleted spelling with no ladder or binding that keeps the Rust is refused
/// before anything is respelled, each with its own line and reason, so the person
/// migrating knows what to write by hand.
#[test]
fn a_deleted_spelling_with_no_mechanical_answer_is_refused_with_its_line() {
  let dir = scratch("unspellable", &[("unspellable.vlt", "unspellable.vlt")]);
  let out = voltaic(&["migrate", "unspellable.vlt"], &dir);
  assert!(!out.status.success(), "a refused file fails the run");
  let shown = stdout(&out);
  for expected in [
    "unspellable.vlt:7: manual: an `if` inside an expression",
    "unspellable.vlt:14: manual: an `if` whose condition spans lines",
    "unspellable.vlt:21: manual: a `case` with one arm",
  ] {
    assert!(shown.contains(expected), "missing `{expected}`:\n{shown}");
  }
  assert!(shown.contains("refused"), "{shown}");
  assert_eq!(
    read(&dir.join("unspellable.vlt")),
    read(&fixture("unspellable.vlt"))
  );
}

/// With nothing recorded there is no original side at all, and the file is
/// refused rather than trusted.
#[test]
fn a_retired_spelling_with_no_recorded_rust_is_refused() {
  let dir = scratch("unrecorded", &[("retired.vlt", "retired.vlt")]);
  let out = voltaic(&["migrate", "retired.vlt"], &dir);
  assert!(!out.status.success());
  assert!(
    stdout(&out).contains("no .xrs or .vrs beside it"),
    "{}",
    stdout(&out)
  );
  assert_eq!(
    read(&dir.join("retired.vlt")),
    read(&fixture("retired.vlt"))
  );
}

/// A recorded output that does not match is a refusal, which is what makes the
/// recorded side a gate and not a formality.
#[test]
fn a_retired_spelling_whose_recorded_rust_differs_is_refused() {
  let dir = scratch(
    "misrecorded",
    &[
      ("retired.vlt", "retired.vlt"),
      ("retired.migrated.vlt", "retired.xrs"),
    ],
  );
  let out = voltaic(&["migrate", "retired.vlt"], &dir);
  assert!(!out.status.success());
  assert!(
    stdout(&out).contains("against retired.xrs"),
    "{}",
    stdout(&out)
  );
  assert_eq!(
    read(&dir.join("retired.vlt")),
    read(&fixture("retired.vlt"))
  );
}

/// Composition has no rewrite the gate can accept: a lambda names its own binder,
/// and Voltaic 1's lowering named it `__vlt_1`, which is reserved. So the file is
/// `manual`, refused with its line, and the nested generics beside it that also
/// close with `>>>` are not counted (docs/MIGRATION.md §6.4).
#[test]
fn a_composition_is_manual_and_a_closing_generic_is_not() {
  let dir = scratch("composition", &[("composition.vlt", "composition.vlt")]);
  let out = voltaic(&["migrate", "composition.vlt"], &dir);
  assert!(!out.status.success());
  let shown = stdout(&out);
  assert!(
    shown.contains("composition.vlt:12: manual: composition"),
    "{shown}"
  );
  assert!(
    !shown.contains("composition.vlt:4:"),
    "the generics are not composition:\n{shown}"
  );
  assert_eq!(
    read(&dir.join("composition.vlt")),
    read(&fixture("composition.vlt"))
  );
}

/// `.sdx` is generation 1's extension (doc 91 §3.4). Migrating renames it, and
/// until then every command that reads one says how to stop using it.
#[test]
fn a_sdx_file_is_renamed_and_migrated() {
  let dir = scratch("sdx", &[("pipeline.vlt", "legacy.sdx")]);
  let out = voltaic(
    &["migrate", "--only", "inner_shadow_rename", "legacy.sdx"],
    &dir,
  );
  assert!(out.status.success(), "{}", stdout(&out));
  assert!(!dir.join("legacy.sdx").exists(), "the .sdx is replaced");
  assert_eq!(
    read(&dir.join("legacy.vlt")),
    read(&fixture("pipeline.migrated.vlt"))
  );
}

#[test]
fn building_a_sdx_file_is_refused_with_a_pointer_to_migrate() {
  let dir = scratch("note", &[("pipeline.vlt", "legacy.sdx")]);
  let out = voltaic(&["build", "legacy.sdx"], &dir);
  assert!(!out.status.success());
  let stderr = String::from_utf8_lossy(&out.stderr);
  assert!(stderr.contains("no longer reads `.sdx`"), "{stderr}");
  assert!(stderr.contains("voltaic migrate legacy.sdx"), "{stderr}");
  assert!(
    stderr.contains("3.0.0"),
    "the note names the release that removed it:\n{stderr}"
  );

  let dir = scratch("quiet", &[("pipeline.vlt", "current.vlt")]);
  let out = voltaic(&["build", "current.vlt"], &dir);
  assert!(!String::from_utf8_lossy(&out.stderr).contains("deprecated"));
}

/// Pass 2 (doc 101 leaf 7): a signature line is deleted only when the
/// generated Rust is byte-identical without it, and the run reports how many
/// were load-bearing. `simplify.vlt` has one that inference reproduces exactly
/// (`depth`, whose `export` moves to the equation) and three it does not.
#[test]
fn simplify_deletes_only_the_signatures_inference_reproduces() {
  let dir = scratch("simplify", &[("simplify.vlt", "simplify.vlt")]);
  let out = voltaic(&["migrate", "--simplify", "simplify.vlt"], &dir);
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&dir.join("simplify.vlt")),
    read(&fixture("simplify.simplified.vlt"))
  );
  assert!(
    stdout(&out).contains("4 signature lines: 1 deleted, 3 load-bearing (75%)"),
    "{}",
    stdout(&out)
  );
}

#[test]
fn a_simplify_dry_run_reports_and_writes_nothing() {
  let dir = scratch("simplify-dry", &[("simplify.vlt", "simplify.vlt")]);
  let out = voltaic(
    &["migrate", "--simplify", "--dry-run", "simplify.vlt"],
    &dir,
  );
  assert!(out.status.success());
  assert!(stdout(&out).contains("1 deleted"), "{}", stdout(&out));
  assert_eq!(
    read(&dir.join("simplify.vlt")),
    read(&fixture("simplify.vlt"))
  );
}

/// Leaf 4's *mark*: a `review` file is written, and the checklist names each
/// construct a person still has to read, so "every review file read by a
/// human" (criterion 4) can be ticked off rather than remembered.
#[test]
fn review_writes_a_checklist_of_what_a_person_must_read() {
  let dir = scratch(
    "review",
    &[
      ("retired.vlt", "retired.vlt"),
      ("retired.vrs", "retired.vrs"),
    ],
  );
  let out = voltaic(
    &[
      "migrate",
      "--dry-run",
      "--review",
      "REVIEW.md",
      "retired.vlt",
    ],
    &dir,
  );
  assert!(out.status.success(), "{}", stdout(&out));
  let listed = read(&dir.join("REVIEW.md"));
  assert!(
    listed.contains("- [ ] retired.vlt:") && listed.contains("review: a `while` loop"),
    "{listed}"
  );
}

/// `migrate --headers` (plan 98, #31): every `instance` block for a class
/// declared in Voltaic, and every inherent block, loses its header. A member
/// taking `self` becomes a receiver equation, one taking none is written
/// `Type::name`, and constants and types name their owner. A foreign trait and
/// a block carrying an attribute keep the header, and so the rewrite of
/// `headers.vlt` is `headers.migrated.vlt` byte for byte. The comment above
/// the first header moves inside the impl, which is the one change in the
/// generated Rust the gate accepts, and it says so.
#[test]
fn headers_are_removed_where_a_receiver_can_say_the_same() {
  let dir = scratch("headers", &[("headers.vlt", "headers.vlt")]);
  let out = voltaic(&["migrate", "--headers", "headers.vlt"], &dir);
  let shown = stdout(&out);
  assert!(out.status.success(), "{shown}");
  assert_eq!(
    read(&dir.join("headers.vlt")),
    read(&fixture("headers.migrated.vlt"))
  );
  assert!(shown.contains("1 rewritten, 0 refused"), "{shown}");
  assert!(
    shown.contains("review: the generated Rust differs only in where a comment sits"),
    "{shown}"
  );
}

#[test]
fn a_file_with_no_header_left_to_remove_is_left_alone() {
  let dir = scratch("headers-again", &[("headers.migrated.vlt", "headers.vlt")]);
  let out = voltaic(&["migrate", "--headers", "headers.vlt"], &dir);
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&dir.join("headers.vlt")),
    read(&fixture("headers.migrated.vlt"))
  );
  assert!(
    stdout(&out).contains("0 rewritten, 0 refused"),
    "{}",
    stdout(&out)
  );
}

/// Industrial/voltaic#302 (a): by default the gate compares the generated Rust
/// after normalising whitespace, parentheses, braces, commas and import order,
/// so the same file that `--strict` refuses migrates, with a note to read.
#[test]
fn by_default_an_import_reordering_passes_the_gate_with_a_note() {
  let dir = scratch("normalised", &[("unformatted.vlt", "unformatted.vlt")]);
  let out = voltaic(&["migrate", "unformatted.vlt"], &dir);
  let shown = stdout(&out);
  assert!(out.status.success(), "{shown}");
  assert!(shown.contains("in spelling only"), "{shown}");
  assert!(shown.contains("--strict"), "{shown}");
}

/// Industrial/voltaic#310: a `|>` chain inside an `if` condition, and a `case` whose
/// scrutinee holds an interpolated string, beside `Ok`. The rows of the migrated ladder
/// repeat the scrutinee; the parser folds them into one `match` only when the copies
/// are equal, and an interpolation holds spanned tokens, so they never were. The
/// recorded Rust (ladder_pipe.vrs) is what voltaic 0.3.0 generated.
#[test]
fn a_pipe_in_a_ladder_condition_and_an_interpolated_scrutinee_migrate_under_the_gate() {
  let dir = scratch(
    "ladder-pipe",
    &[
      ("ladder_pipe.vlt", "ladder_pipe.vlt"),
      ("ladder_pipe.vrs", "ladder_pipe.vrs"),
    ],
  );
  let out = voltaic(
    &[
      "migrate",
      "--only",
      "inner_shadow_rename",
      "ladder_pipe.vlt",
    ],
    &dir,
  );
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&dir.join("ladder_pipe.vlt")),
    read(&fixture("ladder_pipe.migrated.vlt"))
  );
}
/// Industrial/voltaic#319: a braced `data` declaration and a `deriving` clause are respelled
/// brace-free with `@derive`, and the gate sees the same Rust (data_old.vrs).
#[test]
fn a_braced_data_declaration_is_respelled_under_the_gate() {
  let dir = scratch(
    "data-old",
    &[
      ("data_old.vlt", "data_old.vlt"),
      ("data_old.vrs", "data_old.vrs"),
    ],
  );
  let out = voltaic(&["migrate", "data_old.vlt"], &dir);
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&dir.join("data_old.vlt")),
    read(&fixture("data_old.migrated.vlt"))
  );
}
/// Industrial/voltaic#317: `x := x op v` is respelled `x op= v` by the formatter, and the
/// gate accepts it although the generated Rust changes from `x = x + v` to `x += v`
/// (compound.vrs is the Rust of the old form).
#[test]
fn a_compound_assignment_is_respelled_under_the_gate() {
  let dir = scratch(
    "compound",
    &[
      ("compound.vlt", "compound.vlt"),
      ("compound.vrs", "compound.vrs"),
    ],
  );
  let out = voltaic(
    &["migrate", "--only", "inner_shadow_rename", "compound.vlt"],
    &dir,
  );
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&dir.join("compound.vlt")),
    read(&fixture("compound.migrated.vlt"))
  );
}
/// Industrial/voltaic#404: `type Pair<T>` names a generic associated type; juxtaposing
/// it to `type Pair T` would make `Pair` an associated type owned by `T` (#259).
#[test]
fn a_generic_type_name_keeps_its_angle_brackets() {
  let dir = scratch(
    "assoc-generic",
    &[
      ("assoc_generic.vlt", "assoc_generic.vlt"),
      ("assoc_generic.vrs", "assoc_generic.vrs"),
    ],
  );
  let out = voltaic(
    &[
      "migrate",
      "--only",
      "inner_shadow_rename",
      "assoc_generic.vlt",
    ],
    &dir,
  );
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&dir.join("assoc_generic.vlt")),
    read(&fixture("assoc_generic.migrated.vlt"))
  );
}

/// Industrial/voltaic#309: `--original <binary>` builds the original with a generation-1
/// compiler and gates the migration on that Rust, so a file with no `.vrs` beside it
/// migrates. The stand-in binary answers `build <file>` with the recorded Rust, the way
/// voltaic 0.3.0 does; the original is built in a scratch directory, never beside itself.
#[test]
fn original_builds_the_recorded_rust_when_none_sits_beside_the_file() {
  use std::os::unix::fs::PermissionsExt;
  let dir = scratch("original", &[("ladder_pipe.vlt", "ladder_pipe.vlt")]);
  let stand_in = dir.join("voltaic-0.3.0");
  std::fs::write(
    &stand_in,
    format!(
      "#!/bin/sh\n[ \"$1\" = build ] || exit 2\ncp '{}' \"${{2%.vlt}}.vrs\"\n",
      fixture("ladder_pipe.vrs").display()
    ),
  )
  .expect("should write the stand-in");
  std::fs::set_permissions(&stand_in, std::fs::Permissions::from_mode(0o755))
    .expect("should chmod");
  let out = voltaic(
    &[
      "migrate",
      "--only",
      "inner_shadow_rename",
      "--original",
      stand_in.to_str().expect("utf-8 path"),
      "ladder_pipe.vlt",
    ],
    &dir,
  );
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&dir.join("ladder_pipe.vlt")),
    read(&fixture("ladder_pipe.migrated.vlt"))
  );
  assert!(
    !dir.join("ladder_pipe.vrs").exists(),
    "the build must not write beside the original"
  );
}

#[test]
fn original_with_a_missing_binary_refuses_and_leaves_the_file() {
  let dir = scratch(
    "original-missing",
    &[("ladder_pipe.vlt", "ladder_pipe.vlt")],
  );
  let out = voltaic(
    &[
      "migrate",
      "--original",
      "no-such-voltaic",
      "ladder_pipe.vlt",
    ],
    &dir,
  );
  let shown = stdout(&out);
  assert!(shown.contains("refused"), "{shown}");
  assert!(shown.contains("is not a file"), "{shown}");
  assert_eq!(
    read(&dir.join("ladder_pipe.vlt")),
    read(&fixture("ladder_pipe.vlt"))
  );
}

#[test]
fn without_a_record_or_original_the_refusal_names_the_flag() {
  let dir = scratch("original-hint", &[("ladder_pipe.vlt", "ladder_pipe.vlt")]);
  let out = voltaic(&["migrate", "ladder_pipe.vlt"], &dir);
  assert!(stdout(&out).contains("--original"), "{}", stdout(&out));
}

/// The real voltaic 0.3.0, when `.tmp/v030/bin/voltaic` is present (it is not in CI).
#[test]
fn original_with_the_real_030_binary_when_present() {
  let binary = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../.tmp/v030/bin/voltaic");
  if !binary.is_file() {
    return;
  }
  let dir = scratch("original-real", &[("ladder_pipe.vlt", "ladder_pipe.vlt")]);
  let out = voltaic(
    &[
      "migrate",
      "--original",
      binary.to_str().expect("utf-8 path"),
      "ladder_pipe.vlt",
    ],
    &dir,
  );
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&dir.join("ladder_pipe.vlt")),
    read(&fixture("ladder_pipe.migrated.vlt"))
  );
}

/// Slice 7b of #289: a `|>` chain over several lines is joined upward and
/// parenthesised, and the gate proves the Rust equal to what voltaic 0.3.0 recorded
/// (multi_pipe.vrs).
#[test]
fn a_multi_line_pipe_chain_migrates_under_the_gate() {
  let dir = scratch(
    "multi-pipe",
    &[
      ("multi_pipe.vlt", "multi_pipe.vlt"),
      ("multi_pipe.vrs", "multi_pipe.vrs"),
    ],
  );
  let out = voltaic(
    &["migrate", "--only", "inner_shadow_rename", "multi_pipe.vlt"],
    &dir,
  );
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&dir.join("multi_pipe.vlt")),
    read(&fixture("multi_pipe.migrated.vlt"))
  );
}

/// Industrial/voltaic#338: the `--original` path compares the original's sidecar too. The
/// stand-in answers `sig --emit <file>` with a sidecar whose signature differs from the
/// migrated file's, so the migration is reported for review though the Rust is identical.
#[test]
fn original_reports_a_changed_inferred_signature_for_review() {
  use std::os::unix::fs::PermissionsExt;
  let dir = scratch("original-sig", &[("ladder_pipe.vlt", "ladder_pipe.vlt")]);
  let stand_in = dir.join("voltaic-0.3.0");
  std::fs::write(
    &stand_in,
    format!(
      "#!/bin/sh\ncase \"$1\" in\nbuild) cp '{}' \"${{2%.vlt}}.vrs\" ;;\nsig) printf 'cloned : u8 -> u8\\n' > \"$3.sig\" ;;\n*) exit 2 ;;\nesac\n",
      fixture("ladder_pipe.vrs").display()
    ),
  )
  .expect("should write the stand-in");
  std::fs::set_permissions(&stand_in, std::fs::Permissions::from_mode(0o755))
    .expect("should chmod");
  let out = voltaic(
    &[
      "migrate",
      "--original",
      stand_in.to_str().expect("utf-8 path"),
      "ladder_pipe.vlt",
    ],
    &dir,
  );
  let shown = stdout(&out);
  assert!(
    shown.contains("review: the Rust is identical, but the inferred signature changes"),
    "{shown}"
  );
  assert!(shown.contains("cloned : u8 -> u8"), "{shown}");
}

/// Industrial/voltaic#350: `--imports` deletes an import the resolver proves
/// redundant and keeps the rest. `HashMap` and `Shape` resolve to the paths their
/// imports name; `area` is lowercase and stays. The generated Rust gates every
/// deletion, and a second run changes nothing.
#[test]
fn imports_deletes_only_the_imports_the_resolver_proves() {
  let root = std::env::temp_dir().join(format!("voltaic-migrate-imports-{}", std::process::id()));
  std::fs::remove_dir_all(&root).ok();
  let vlt = root.join("crates/demo/vlt");
  std::fs::create_dir_all(&vlt).expect("should create a crate");
  std::fs::copy(fixture("imports.workspace.toml"), root.join("Cargo.toml")).expect("should copy");
  std::fs::copy(
    fixture("imports.crate.toml"),
    root.join("crates/demo/Cargo.toml"),
  )
  .expect("should copy");
  std::fs::copy(fixture("shapes.vlt"), vlt.join("shapes.vlt")).expect("should copy");
  std::fs::copy(fixture("imports.vlt"), vlt.join("imports.vlt")).expect("should copy");
  let out = voltaic(&["migrate", "--imports", "imports.vlt"], &vlt);
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&vlt.join("imports.vlt")),
    read(&fixture("imports.migrated.vlt"))
  );
  assert!(
    stdout(&out).contains("2 import names removed, 1 kept"),
    "{}",
    stdout(&out)
  );
  let again = voltaic(&["migrate", "--imports", "imports.vlt"], &vlt);
  assert!(
    stdout(&again).contains("0 import names removed, 1 kept"),
    "{}",
    stdout(&again)
  );
}

/// Industrial/voltaic#350 PR 3b: `--imports` keeps an import whose name is spelled
/// only inside a `rust """` hatch (`HashMap`) or a macro argument (`Shape`). The
/// resolver cannot see either, and deleting the import broke `voltaic-emit`.
/// Removing the guard in `imports_command.vlt` makes this fail.
#[test]
fn imports_keeps_names_spelled_only_in_a_hatch_or_a_macro_argument() {
  let root = std::env::temp_dir().join(format!("voltaic-migrate-opaque-{}", std::process::id()));
  std::fs::remove_dir_all(&root).ok();
  let vlt = root.join("crates/demo/vlt");
  std::fs::create_dir_all(&vlt).expect("should create a crate");
  std::fs::copy(fixture("imports.workspace.toml"), root.join("Cargo.toml")).expect("should copy");
  std::fs::copy(
    fixture("imports.crate.toml"),
    root.join("crates/demo/Cargo.toml"),
  )
  .expect("should copy");
  std::fs::copy(fixture("shapes.vlt"), vlt.join("shapes.vlt")).expect("should copy");
  std::fs::copy(
    fixture("imports_opaque.vlt"),
    vlt.join("imports_opaque.vlt"),
  )
  .expect("should copy");
  let out = voltaic(&["migrate", "--imports", "imports_opaque.vlt"], &vlt);
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&vlt.join("imports_opaque.vlt")),
    read(&fixture("imports_opaque.expected.vlt"))
  );
  assert!(
    stdout(&out).contains("0 import names removed, 2 kept"),
    "{}",
    stdout(&out)
  );
}

/// A file that only spells the opt-in inside a string is not opted in: its
/// statement-position `?` must survive `--propagate` (#332 PR 2d).
#[test]
fn propagate_does_not_mistake_a_string_for_the_opt_in() {
  let root = std::env::temp_dir().join(format!(
    "voltaic-migrate-propagate-literal-{}",
    std::process::id()
  ));
  std::fs::remove_dir_all(&root).ok();
  std::fs::create_dir_all(&root).expect("should create a directory");
  std::fs::copy(
    fixture("propagate_literal.vlt"),
    root.join("propagate_literal.vlt"),
  )
  .expect("should copy");
  let out = voltaic(&["migrate", "--propagate", "propagate_literal.vlt"], &root);
  assert!(out.status.success(), "{}", stdout(&out));
  let migrated = read(&root.join("propagate_literal.vlt"));
  assert!(migrated.starts_with("@!voltaic::propagate\n"), "{migrated}");
  assert!(!migrated.contains("(half n)?"), "{migrated}");
}

/// Industrial/voltaic#332 PR 2e: a `?` after a chain-final `.map_err` or `.ok_or`
/// is dropped, and a chain-final call whose Result is kept as a value gets `~`.
/// The `?` must wrap the whole chain in parentheses: written bare, it binds to
/// the last argument.
#[test]
fn propagate_drops_the_question_mark_after_a_chain_final_call() {
  let root = scratch(
    "propagate-chain",
    &[("propagate_chain.vlt", "propagate_chain.vlt")],
  );
  let out = voltaic(&["migrate", "--propagate", "propagate_chain.vlt"], &root);
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&root.join("propagate_chain.vlt")),
    read(&fixture("propagate_chain.migrated.vlt"))
  );
  assert!(
    stdout(&out).contains("1 calls reified with `~`, 0 kept, 2 `?` dropped"),
    "{}",
    stdout(&out)
  );
  let again = voltaic(&["migrate", "--propagate", "propagate_chain.vlt"], &root);
  assert!(again.status.success(), "{}", stdout(&again));
  assert_eq!(
    read(&root.join("propagate_chain.vlt")),
    read(&fixture("propagate_chain.migrated.vlt"))
  );
  assert!(
    stdout(&again).contains("0 calls reified with `~`") && stdout(&again).contains("0 `?` dropped"),
    "{}",
    stdout(&again)
  );
}

/// Industrial/voltaic#332 PR 2, step 1: `--propagate` puts `~` on a fallible call
/// whose Result is kept as a value inside a function that could propagate it,
/// and leaves explicit `?`, discharge forms and non-admitting functions alone.
/// The generated Rust gates every insertion, and a second run changes nothing.
#[test]
fn propagate_reifies_the_results_a_function_keeps() {
  let root = std::env::temp_dir().join(format!("voltaic-migrate-propagate-{}", std::process::id()));
  std::fs::remove_dir_all(&root).ok();
  std::fs::create_dir_all(&root).expect("should create a directory");
  std::fs::copy(fixture("propagate.vlt"), root.join("propagate.vlt")).expect("should copy");
  let out = voltaic(&["migrate", "--propagate", "propagate.vlt"], &root);
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&root.join("propagate.vlt")),
    read(&fixture("propagate.migrated.vlt"))
  );
  assert!(
    stdout(&out).contains("1 calls reified with `~`, 0 kept, 1 `?` dropped"),
    "{}",
    stdout(&out)
  );
  let again = voltaic(&["migrate", "--propagate", "propagate.vlt"], &root);
  assert!(
    stdout(&again).contains("0 calls reified with"),
    "{}",
    stdout(&again)
  );
}

/// #315: `--interpolation` reads the retired `#{x:spec}` spelling and writes `{x | spec}`
/// with literal braces doubled, leaving comments and macro bodies alone; the migrated file
/// then builds to the Rust recorded beside it, which is the Rust the old spelling meant.
#[test]
fn the_old_interpolation_spelling_is_migrated_to_braces_with_identical_rust() {
  let dir = scratch(
    "interpolation",
    &[
      ("interpolation.vlt", "interpolation.vlt"),
      ("interpolation.vrs", "interpolation.vrs"),
    ],
  );
  let out = voltaic(&["migrate", "--interpolation", "interpolation.vlt"], &dir);
  assert!(
    out.status.success(),
    "{}{}",
    stdout(&out),
    String::from_utf8_lossy(&out.stderr)
  );
  assert_eq!(
    read(&dir.join("interpolation.vlt")),
    read(&fixture("interpolation.migrated.vlt"))
  );
  let built = voltaic(&["build", "interpolation.vlt"], &dir);
  assert!(
    built.status.success(),
    "{}{}",
    stdout(&built),
    String::from_utf8_lossy(&built.stderr)
  );
  assert_eq!(
    read(&dir.join("interpolation.vrs")),
    read(&fixture("interpolation.vrs"))
  );
}

/// `migrate --members` (#320 PR 2b): a receiver equation `name (self T) … = …`
/// whose type is declared as a data in the same file moves under it as a
/// member, and the generated Rust is the same. `members.migrated.vlt` is the
/// rewrite of `members.vlt` byte for byte, and a second run changes nothing.
#[test]
fn receiver_equations_move_under_their_type_in_the_same_file() {
  let dir = scratch("members", &[("members.vlt", "members.vlt")]);
  let out = voltaic(&["migrate", "--members", "members.vlt"], &dir);
  let shown = stdout(&out);
  assert!(out.status.success(), "{shown}");
  assert_eq!(
    read(&dir.join("members.vlt")),
    read(&fixture("members.migrated.vlt"))
  );
  assert!(shown.contains("5 receiver equations moved"), "{shown}");
  let again = scratch("members-again", &[("members.migrated.vlt", "members.vlt")]);
  let out = voltaic(&["migrate", "--members", "members.vlt"], &again);
  assert!(
    stdout(&out).contains("0 receiver equations moved"),
    "{}",
    stdout(&out)
  );
}

/// A receiver that is not the first parameter (#320): the member keeps the
/// signature's order, so `minus : u32 -> &self -> u32` stays as written and the
/// equation drops the receiver wherever it sat. The Rust is the same.
#[test]
fn a_receiver_that_is_not_first_moves_under_its_type() {
  let dir = scratch(
    "members-nonfirst",
    &[("members_nonfirst.vlt", "members.vlt")],
  );
  let out = voltaic(&["migrate", "--members", "members.vlt"], &dir);
  let shown = stdout(&out);
  assert!(out.status.success(), "{shown}");
  assert_eq!(
    read(&dir.join("members.vlt")),
    read(&fixture("members_nonfirst.migrated.vlt"))
  );
  assert!(shown.contains("4 receiver equations moved"), "{shown}");
}

/// A receiver not named `self` (#320): the equation moves and the receiver
/// becomes `it` in its body; a body that already binds `it` stays a free
/// equation. The Rust is the same.
#[test]
fn a_receiver_named_otherwise_moves_and_is_renamed() {
  let dir = scratch("members-renamed", &[("members_renamed.vlt", "members.vlt")]);
  let out = voltaic(&["migrate", "--members", "members.vlt"], &dir);
  let shown = stdout(&out);
  assert!(out.status.success(), "{shown}");
  assert_eq!(
    read(&dir.join("members.vlt")),
    read(&fixture("members_renamed.migrated.vlt"))
  );
  assert!(shown.contains("2 receiver equations moved"), "{shown}");
  assert!(shown.contains("would capture"), "{shown}");
}

/// A sum type (#320): the receiver equations move under the `data`, after its
/// variants, and the receiver stays `self` in their bodies. The Rust is the same.
#[test]
fn receiver_equations_on_a_sum_type_move_under_its_variants() {
  let dir = scratch("members-sum", &[("members_sum.vlt", "members_sum.vlt")]);
  let out = voltaic(&["migrate", "--members", "members_sum.vlt"], &dir);
  let shown = stdout(&out);
  assert!(out.status.success(), "{shown}");
  assert_eq!(
    read(&dir.join("members_sum.vlt")),
    read(&fixture("members_sum.migrated.vlt"))
  );
  assert!(shown.contains("4 receiver equations moved"), "{shown}");
}

/// A class-implementing receiver equation (#320) moves into a nested class
/// block under its data, grouped per class, with the class's signature
/// restated; an inherent member stays above the block. The Rust is the same.
#[test]
fn class_equations_move_into_a_class_block_under_their_type() {
  let dir = scratch(
    "members-class",
    &[("members_class.vlt", "members_class.vlt")],
  );
  let out = voltaic(&["migrate", "--members", "members_class.vlt"], &dir);
  let shown = stdout(&out);
  assert!(out.status.success(), "{shown}");
  assert_eq!(
    read(&dir.join("members_class.vlt")),
    read(&fixture("members_class.migrated.vlt"))
  );
  assert!(shown.contains("4 receiver equations moved"), "{shown}");
}

/// A unit `data` takes no member block, so its receiver equation stays (#320).
#[test]
fn a_receiver_equation_on_a_unit_data_stays_put() {
  let dir = scratch("members-unit", &[("members_unit.vlt", "members_unit.vlt")]);
  let out = voltaic(&["migrate", "--members", "members_unit.vlt"], &dir);
  let shown = stdout(&out);
  assert!(out.status.success(), "{shown}");
  assert_eq!(
    read(&dir.join("members_unit.vlt")),
    read(&fixture("members_unit.vlt"))
  );
  assert!(shown.contains("0 receiver equations moved"), "{shown}");
}

/// Equations whose receiver spells the lifetimes or type parameters of a
/// same-file type move under it (#320).
#[test]
fn equations_over_a_lifetime_or_type_parameter_type_move_under_it() {
  let dir = scratch(
    "members-generic",
    &[("members_generic.vlt", "members_generic.vlt")],
  );
  let out = voltaic(&["migrate", "--members", "members_generic.vlt"], &dir);
  let shown = stdout(&out);
  assert!(out.status.success(), "{shown}");
  assert_eq!(
    read(&dir.join("members_generic.vlt")),
    read(&fixture("members_generic.migrated.vlt"))
  );
  assert!(shown.contains("3 receiver equations moved"), "{shown}");
}

/// A generic type's `impl<'a> Cursor<'a>` is compared like any other impl: the
/// equations it gathers may sit apart in the original, and the gate must not
/// read their reordering as a change of meaning (#320).
#[test]
fn equations_over_a_lifetime_type_move_though_the_impl_gathers_them() {
  let dir = scratch(
    "members-generic-apart",
    &[("members_generic_apart.vlt", "members_generic_apart.vlt")],
  );
  let out = voltaic(&["migrate", "--members", "members_generic_apart.vlt"], &dir);
  let shown = stdout(&out);
  assert!(out.status.success(), "{shown}");
  assert_eq!(
    read(&dir.join("members_generic_apart.vlt")),
    read(&fixture("members_generic_apart.migrated.vlt"))
  );
  assert!(shown.contains("2 receiver equations moved"), "{shown}");
}

/// A parameter named like a field blocks the move again, now for a different
/// reason: inside the record it would be a binder reusing a field's name, which
/// #516 refuses with `VLT0302`, so the gate keeps the equation where it is and
/// moves the other one. Until #516 the move went through and the field was
/// reached through `it` (#320).
#[test]
fn a_parameter_that_shadows_a_field_stays_outside_its_type() {
  let dir = scratch(
    "members-partial",
    &[("members_partial.vlt", "members_partial.vlt")],
  );
  let out = voltaic(&["migrate", "--members", "members_partial.vlt"], &dir);
  let shown = stdout(&out);
  assert!(out.status.success(), "{shown}");
  assert_eq!(
    read(&dir.join("members_partial.vlt")),
    read(&fixture("members_partial.migrated.vlt"))
  );
  assert!(shown.contains("1 receiver equations moved"), "{shown}");
}

/// A newtype and a union (#320): the receiver equations move under the
/// declaration like those of a sum type. The Rust is the same.
#[test]
fn receiver_equations_move_under_a_newtype_and_a_union() {
  let dir = scratch("members-newtype", &[("members_newtype.vlt", "members.vlt")]);
  let out = voltaic(&["migrate", "--members", "members.vlt"], &dir);
  let shown = stdout(&out);
  assert!(out.status.success(), "{shown}");
  assert_eq!(
    read(&dir.join("members.vlt")),
    read(&fixture("members_newtype.migrated.vlt"))
  );
  assert!(shown.contains("2 receiver equations moved"), "{shown}");
}

/// `migrate --it` (#320 S1): a receiver `(self T)` and `self.field` in the
/// body become `it`; strings and comments keep the word, a second run changes nothing.
#[test]
fn self_in_value_position_becomes_it() {
  let dir = scratch("it", &[("it.vlt", "it.vlt")]);
  let out = voltaic(&["migrate", "--it", "it.vlt"], &dir);
  let shown = stdout(&out);
  assert!(out.status.success(), "{shown}");
  assert_eq!(read(&dir.join("it.vlt")), read(&fixture("it.migrated.vlt")));
  assert!(shown.contains("6 receiver equations respelled"), "{shown}");
  let again = scratch("it-again", &[("it.migrated.vlt", "it.vlt")]);
  let out = voltaic(&["migrate", "--it", "it.vlt"], &again);
  assert!(
    stdout(&out).contains("0 receiver equations respelled"),
    "{}",
    stdout(&out)
  );
}

/// An equation that already binds `it` is refused by name; the others still move.
#[test]
fn it_is_refused_where_it_is_already_bound() {
  let dir = scratch("it-capture", &[("it_capture.vlt", "it.vlt")]);
  let out = voltaic(&["migrate", "--it", "it.vlt"], &dir);
  let shown = stdout(&out);
  assert!(out.status.success(), "{shown}");
  assert_eq!(
    read(&dir.join("it.vlt")),
    read(&fixture("it_capture.migrated.vlt"))
  );
  assert!(
    shown.contains("`it` is already bound in `twice`"),
    "{shown}"
  );
}

/// `migrate --receivers` (#320 S5): a borrowed receiver becomes implicit, an
/// owned or non-first one a receiver equation; a second run changes nothing.
#[test]
fn member_receivers_are_dropped_or_become_receiver_equations() {
  let dir = scratch("receivers", &[("receivers.vlt", "r.vlt")]);
  let out = voltaic(&["migrate", "--receivers", "r.vlt"], &dir);
  let shown = stdout(&out);
  assert!(out.status.success(), "{shown}");
  assert_eq!(
    read(&dir.join("r.vlt")),
    read(&fixture("receivers.migrated.vlt"))
  );
  assert!(shown.contains("5 member receivers respelled"), "{shown}");
  let again = scratch("receivers-again", &[("receivers.migrated.vlt", "r.vlt")]);
  let out = voltaic(&["migrate", "--receivers", "r.vlt"], &again);
  assert!(
    stdout(&out).contains("0 member receivers respelled"),
    "{}",
    stdout(&out)
  );
}

/// A written mode that inference would change is refused by name; the rest still move.
#[test]
fn a_receiver_whose_inferred_mode_differs_is_refused_by_name() {
  let dir = scratch("receivers-mode", &[("receivers_mode.vlt", "m.vlt")]);
  let out = voltaic(&["migrate", "--receivers", "m.vlt"], &dir);
  let shown = stdout(&out);
  assert!(out.status.success(), "{shown}");
  assert_eq!(
    read(&dir.join("m.vlt")),
    read(&fixture("receivers_mode.migrated.vlt"))
  );
  assert!(
    shown.contains("`read`: respelling is refused: the generated Rust differs"),
    "{shown}"
  );
}

/// #656: a retired spelling inside a hole of a triple-quoted string is respelled; the
/// hole's span is in the dedented body, so it is mapped back to the source first.
#[test]
fn a_hole_in_a_triple_quoted_string_is_respelled() {
  let dir = scratch(
    "self_triple",
    &[("retired_self_triple.vlt", "retired_self_triple.vlt")],
  );
  let out = voltaic(
    &[
      "migrate",
      "--only",
      "inner_shadow_rename",
      "retired_self_triple.vlt",
    ],
    &dir,
  );
  assert!(out.status.success(), "{}", stdout(&out));
  assert_eq!(
    read(&dir.join("retired_self_triple.vlt")),
    read(&fixture("retired_self_triple.migrated.vlt"))
  );
}

/// #655: a non-strict refusal names the first difference the gate does not forgive.
/// `retired_drift.vrs` is `retired.vrs` with a blank line first, which the gate
/// forgives, and `"huge"` for `"big"`, which it does not.
#[test]
fn a_refusal_reports_the_difference_that_survives_normalisation() {
  let dir = scratch(
    "drift",
    &[
      ("retired.vlt", "retired.vlt"),
      ("retired_drift.vrs", "retired.vrs"),
    ],
  );
  let out = voltaic(&["migrate", "retired.vlt"], &dir);
  let shown = stdout(&out);
  assert!(!out.status.success(), "{shown}");
  assert!(shown.contains("\"huge\""), "{shown}");
  assert!(shown.contains("\"big\""), "{shown}");
  assert_eq!(
    read(&dir.join("retired.vlt")),
    read(&fixture("retired.vlt"))
  );
}

/// A `pub` or `pub(crate)` receiver equation is respelled with `it` like any other.
#[test]
fn a_public_receiver_equation_becomes_it() {
  let dir = scratch("it-pub", &[("it_pub.vlt", "it.vlt")]);
  let out = voltaic(&["migrate", "--it", "it.vlt"], &dir);
  let shown = stdout(&out);
  assert!(out.status.success(), "{shown}");
  assert_eq!(
    read(&dir.join("it.vlt")),
    read(&fixture("it_pub.migrated.vlt"))
  );
  assert!(shown.contains("2 receiver equations respelled"), "{shown}");
}

/// #664: the migrator reads a generation-1 (0.x) file directly. `generation_one.vlt`
/// holds `if`, `for` and `case`/`of`, no 3.x compiler reads it, and the default pass
/// still classifies each as a respell (`review`, not `manual`) and, as a dry run,
/// writes nothing. A real run needs `--original <the 0.x binary>` to build the old
/// Rust, which no test can assume is installed; `docs/MIGRATION.md`, "Which release you start from", has the commands.
#[test]
fn a_generation_one_file_is_classified_for_respelling_and_left_alone_by_a_dry_run() {
  let dir = scratch("gen1", &[("generation_one.vlt", "generation_one.vlt")]);
  let out = voltaic(&["migrate", "--dry-run", "generation_one.vlt"], &dir);
  let shown = stdout(&out);
  assert!(out.status.success(), "{shown}");
  for construct in ["an `if` statement", "a `for` loop", "a `case` expression"] {
    assert!(shown.contains(construct), "{shown}");
  }
  assert!(shown.contains("0 manual"), "{shown}");
  assert_eq!(
    read(&dir.join("generation_one.vlt")),
    read(&fixture("generation_one.vlt"))
  );
}
