//! The 4.0 rewrites run in doc 142 §3.1's order or not at all. A rewrite reads its
//! input as 3.x, so one that runs after a later rewrite has written 4.0 text can misread
//! it and still pass its gate: `reassign` respells `x := n` as `x = n`, and
//! `shadow_rename` then takes the assignment for a shadow. The run refuses that, within
//! one run and, through the file's ledger (`<file>.migrate4`), across invocations.
//!
//! The fixture is `migrate4/order/assigned_loop.vlt.md`.

use std::path::{Path, PathBuf};
use std::process::{Command, Output};

use voltaic_driver::{DEFAULT_PASS, Outcome, Rewrite, ledger_of, migrate_after};

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/migrate4")
    .join(name)
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

fn no_sidecar(_: &Path, _: &str) -> Result<String, String> {
  Ok(String::new())
}

fn named(name: &str) -> Rewrite {
  *DEFAULT_PASS
    .iter()
    .find(|rewrite| rewrite.name == name)
    .unwrap_or_else(|| panic!("no rewrite is named {name}"))
}

fn run(rewrites: &[&str], history: &[(String, bool)]) -> (String, Outcome) {
  let path = fixture("order/assigned_loop.vlt.md");
  let page = read(&path);
  let list: Vec<Rewrite> = rewrites.iter().map(|name| named(name)).collect();
  let outcome = migrate_after(&path, &page, &list, no_sidecar, history);
  (page, outcome)
}

fn refused_naming_both(outcome: &Outcome, refused: &str, later: &str) {
  let stopped = outcome
    .stopped
    .as_ref()
    .unwrap_or_else(|| panic!("{refused} after {later} should be refused"));
  assert_eq!(stopped.rewrite, refused);
  let reason = &stopped.refusal.reason;
  assert!(reason.starts_with("out of order"), "{reason}");
  assert!(reason.contains(&format!("`{refused}`")), "{reason}");
  assert!(reason.contains(&format!("`{later}`")), "{reason}");
  assert!(
    reason.contains(&format!("run `{refused}` and after it `{later}`")),
    "the refusal gives the order: {reason}"
  );
}

#[test]
fn in_order_the_loop_still_assigns() {
  let (_, outcome) = run(&["shadow_rename", "reassign"], &[]);
  assert_eq!(outcome.stopped, None);
  assert_eq!(outcome.applied, ["reassign"]);
  assert!(outcome.text.contains("    x = n\n"), "{}", outcome.text);
  assert!(!outcome.text.contains("x_inner = n"), "{}", outcome.text);
  assert_eq!(
    outcome.ran,
    [
      ("shadow_rename".to_string(), false),
      ("reassign".to_string(), true)
    ]
  );
}

#[test]
fn in_one_run_shadow_rename_after_reassign_is_refused() {
  let (_, outcome) = run(&["reassign", "shadow_rename"], &[]);
  refused_naming_both(&outcome, "shadow_rename", "reassign");
  assert_eq!(outcome.applied, ["reassign"], "reassign's own work is kept");
  assert!(outcome.text.contains("    x = n\n"));
  assert!(!outcome.text.contains("x_inner = n"));
}

#[test]
fn across_runs_the_ledger_refuses_it() {
  let (page, outcome) = run(&["shadow_rename"], &[("reassign".to_string(), true)]);
  refused_naming_both(&outcome, "shadow_rename", "reassign");
  assert_eq!(outcome.text, page, "nothing is written");
}

#[test]
fn a_later_rewrite_that_changed_nothing_does_not_refuse_and_runs_again() {
  let path = fixture("commute/shadow_reassign.vlt.md");
  let page = read(&path);
  let list = [named("shadow_rename"), named("reassign")];
  let outcome = migrate_after(
    &path,
    &page,
    &list,
    no_sidecar,
    &[("reassign".to_string(), false)],
  );
  assert_eq!(outcome.stopped, None);
  assert_eq!(
    outcome.applied,
    ["shadow_rename", "reassign"],
    "shadow_rename changed the file, so reassign runs again on its text"
  );
  assert!(outcome.text.contains("    best = n * 3\n"));
}

#[test]
fn a_rerun_skips_what_the_ledger_records() {
  let (_, first) = run(&["shadow_rename", "reassign"], &[]);
  let path = fixture("order/assigned_loop.vlt.md");
  let list = [named("shadow_rename"), named("reassign")];
  let again = migrate_after(&path, &first.text, &list, no_sidecar, &first.ran);
  assert_eq!(again.stopped, None);
  assert!(again.applied.is_empty());
  assert_eq!(again.text, first.text);
}

fn scratch(tag: &str) -> PathBuf {
  let dir = std::env::temp_dir().join(format!("voltaic-order-{tag}-{}", std::process::id()));
  std::fs::remove_dir_all(&dir).ok();
  std::fs::create_dir_all(&dir).expect("should create a scratch directory");
  dir
}

fn voltaic(args: &[&str], dir: &Path) -> Output {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(args)
    .current_dir(dir)
    .output()
    .expect("should run the voltaic binary")
}

#[test]
fn two_invocations_out_of_order_are_refused_by_the_binary() {
  let dir = scratch("cli");
  let page = dir.join("assigned_loop.vlt.md");
  std::fs::copy(fixture("order/assigned_loop.vlt.md"), &page).expect("should copy");
  let first = voltaic(
    &["migrate", "--only", "reassign", "assigned_loop.vlt.md"],
    &dir,
  );
  assert!(
    first.status.success(),
    "{}",
    String::from_utf8_lossy(&first.stderr)
  );
  let assigned = read(&page);
  assert!(assigned.contains("    x = n\n"));
  assert_eq!(ledger_of(&page), [("reassign".to_string(), true)]);
  let second = voltaic(
    &["migrate", "--only", "shadow_rename", "assigned_loop.vlt.md"],
    &dir,
  );
  let said = format!(
    "{}{}",
    String::from_utf8_lossy(&second.stdout),
    String::from_utf8_lossy(&second.stderr)
  );
  assert!(said.contains("out of order"), "{said}");
  assert!(
    said.contains("`shadow_rename`") && said.contains("`reassign`"),
    "{said}"
  );
  assert_eq!(
    read(&page),
    assigned,
    "the file is left as reassign wrote it"
  );
  std::fs::remove_dir_all(&dir).ok();
}
