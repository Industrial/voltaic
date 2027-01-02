//! The `mut`, `borrow` and `move` rewrites, #518, #514 and #519 (doc 141 §4.4, §6.4,
//! §8.4): each
//! deletes what its inference would write anyway, gated on byte-identical
//! Rust. Neither is registered in the default pass yet, so the test hands the
//! rewrite to the run itself.
//!
//! `migrate4/{mut,borrow,move}/written.vlt.md` each
//! hold deletions and one case kept, named in their prose; the
//! `.migrated.vlt.md` beside each is the expected text. `VOLTAIC_UPDATE=1`
//! rewrites it and then fails.

use std::path::{Path, PathBuf};

use voltaic_driver::{BORROW, MOVE, MUT, Rewrite, migrate_text, prose_of};

fn fixture(topic: &str, name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/migrate4")
    .join(topic)
    .join(name)
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

fn no_sidecar(_: &Path, _: &str) -> Result<String, String> {
  Ok(String::new())
}

fn migrates(topic: &str, rewrite: Rewrite) {
  migrates_case(topic, "written", rewrite);
}

fn migrates_case(topic: &str, case: &str, rewrite: Rewrite) {
  let path = fixture(topic, &format!("{case}.vlt.md"));
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[rewrite], no_sidecar);
  assert_eq!(outcome.stopped, None, "the rewrite should pass its gate");
  assert_eq!(outcome.applied, vec![rewrite.name]);
  assert_eq!(
    prose_of(&path, &outcome.text),
    prose_of(&path, &page),
    "the prose is untouched"
  );
  let expected = fixture(topic, &format!("{case}.migrated.vlt.md"));
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, &outcome.text).expect("should write the expectation");
    panic!("rewrote {}: review it", expected.display());
  }
  assert_eq!(outcome.text, read(&expected));
  let again = migrate_text(&path, &outcome.text, &[rewrite], no_sidecar);
  assert!(
    again.applied.is_empty(),
    "a migrated file is unchanged by a second run"
  );
}

#[test]
fn an_inferable_mut_goes_and_an_unused_one_stays() {
  migrates("mut", MUT);
}

#[test]
fn an_inferable_borrow_goes_and_a_generic_one_stays() {
  migrates("borrow", BORROW);
}

/// #505: deleting `&file` would leave `generated` unsettled where `shown
/// generated` reads it, so the borrow the inference wrote there would go. The
/// deletion in that definition goes back; the one in `count` stays.
#[test]
fn a_borrow_whose_deletion_unsettles_another_argument_stays() {
  migrates_case("borrow", "unsettled", BORROW);
}

#[test]
fn an_inferable_move_goes_and_an_unseen_one_stays() {
  migrates("move", MOVE);
}

/// #697: a `mut` that only the standard library's signatures prove stays
/// written, because `bootstrap.sh` builds a clean clone with no
/// `target/voltaic/sigs`. The page is copied beside a cut-down std sidecar so
/// the test does not depend on what this checkout's `target/` holds.
#[test]
fn a_mut_only_the_std_signatures_prove_is_kept() {
  let dir = std::env::temp_dir().join(format!("voltaic-mut-std-{}", std::process::id()));
  let sigs = dir.join("target/voltaic/sigs");
  std::fs::create_dir_all(&sigs).expect("should create a scratch directory");
  std::fs::copy(fixture("mut_std", "lock.txt"), dir.join("Cargo.lock"))
    .expect("should copy the lock");
  std::fs::copy(
    fixture("mut_std", "std-sig.txt"),
    sigs.join(format!(
      "std-probe-{}.vlt.sig",
      voltaic_driver::RUSTDOC_FORMAT
    )),
  )
  .expect("should copy the sidecar");
  let path = dir.join("unescaped.vlt.md");
  let page = read(&fixture("mut_std", "unescaped.vlt.md"));
  std::fs::write(&path, &page).expect("should copy the page");

  let bare = page.replace("  mut args = ", "  args = ");
  let code = voltaic_driver::voltaic_text(&path, bare);
  let with_std = voltaic_driver::transpile(&path, &code).expect("the page should build");
  assert!(
    with_std.contains("let mut args"),
    "the sidecar is what proves `args` mutable:\n{with_std}"
  );

  let outcome = migrate_text(&path, &page, &[MUT], no_sidecar);
  std::fs::remove_dir_all(&dir).ok();
  assert_eq!(outcome.stopped, None, "the rewrite should pass its gate");
  assert!(
    outcome.text.contains("  mut args = std::env::args ()"),
    "a `mut` only std proves is kept:\n{}",
    outcome.text
  );
  let expected = fixture("mut_std", "unescaped.migrated.vlt.md");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, &outcome.text).expect("should write the expectation");
    panic!("rewrote {}: review it", expected.display());
  }
  assert_eq!(outcome.text, read(&expected));
}

/// #703: the `borrow` twin of #697. A `&mut` before an argument whose type
/// only `Vec::new`'s std signature settles stays written, because the clean
/// clone's bootstrap has no `target/voltaic/sigs`; one before an annotated
/// binding goes.
#[test]
fn a_borrow_only_the_std_signatures_prove_is_kept() {
  let dir = std::env::temp_dir().join(format!("voltaic-borrow-std-{}", std::process::id()));
  let sigs = dir.join("target/voltaic/sigs");
  std::fs::create_dir_all(&sigs).expect("should create a scratch directory");
  std::fs::copy(fixture("borrow_std", "lock.txt"), dir.join("Cargo.lock"))
    .expect("should copy the lock");
  std::fs::copy(
    fixture("borrow_std", "std-sig.txt"),
    sigs.join(format!(
      "std-probe-{}.vlt.sig",
      voltaic_driver::RUSTDOC_FORMAT
    )),
  )
  .expect("should copy the sidecar");
  let path = dir.join("gathered.vlt.md");
  let page = read(&fixture("borrow_std", "gathered.vlt.md"));
  std::fs::write(&path, &page).expect("should copy the page");

  let bare = page.replace("gather (&mut found) n", "gather found n");
  let code = voltaic_driver::voltaic_text(&path, bare);
  let with_std = voltaic_driver::transpile(&path, &code).expect("the page should build");
  assert!(
    with_std.contains("gather(&mut found, n)"),
    "the sidecar is what proves `found` borrowed:\n{with_std}"
  );

  let outcome = migrate_text(&path, &page, &[BORROW], no_sidecar);
  std::fs::remove_dir_all(&dir).ok();
  assert_eq!(outcome.stopped, None, "the rewrite should pass its gate");
  assert!(
    outcome.text.contains("gather (&mut found) n"),
    "a borrow only std proves is kept:\n{}",
    outcome.text
  );
  let expected = fixture("borrow_std", "gathered.migrated.vlt.md");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, &outcome.text).expect("should write the expectation");
    panic!("rewrote {}: review it", expected.display());
  }
  assert_eq!(outcome.text, read(&expected));
}
