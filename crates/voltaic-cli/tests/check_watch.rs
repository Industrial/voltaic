//! `voltaic check --watch`: Lattice's provisional findings first, rustc's
//! verdict after, and a new save cancels a rustc pass that has not answered.
//!
//! Industrial/voltaic#39 slice 2 (`docs/109 - 111 - The Query Layer.md` §5).
//! Like `watch.rs`, these spawn the real binary and poll for an outcome under a
//! generous ceiling rather than sleeping a fixed interval. stderr goes to a
//! file, so reading it can never block the child.

mod support;

use std::path::{Path, PathBuf};
use std::process::{Child, Command, Stdio};
use std::time::{Duration, Instant};

const CEILING: Duration = Duration::from_secs(30);

struct Checking {
  child: Child,
  dir: PathBuf,
}

impl Drop for Checking {
  fn drop(&mut self) {
    self.child.kill().ok();
    self.child.wait().ok();
    std::fs::remove_dir_all(&self.dir).ok();
  }
}

fn fixture(name: &str) -> String {
  let path = Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/check_watch")
    .join(name);
  std::fs::read_to_string(&path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

impl Checking {
  fn start(tag: &str, initial: &str, debounce_ms: u64) -> Self {
    let dir =
      std::env::temp_dir().join(format!("voltaic-check-watch-{tag}-{}", std::process::id()));
    std::fs::remove_dir_all(&dir).ok();
    std::fs::create_dir_all(&dir).expect("should create the scratch directory");
    std::fs::write(dir.join("main.vlt.md"), fixture(initial)).expect("should write the source");
    let log = std::fs::File::create(dir.join("stderr.log")).expect("should create the log");
    let child = Command::new(env!("CARGO_BIN_EXE_voltaic"))
      .arg("check")
      .arg("--watch")
      .arg(dir.join("main.vlt.md"))
      .arg("--plain")
      .env("VOLTAIC_CHECK_DEBOUNCE_MS", debounce_ms.to_string())
      .stdout(Stdio::null())
      .stderr(Stdio::from(log))
      .spawn()
      .expect("should spawn voltaic check --watch");
    Self { child, dir }
  }

  fn save(&self, name: &str) {
    std::fs::write(self.dir.join("main.vlt.md"), fixture(name)).expect("should rewrite the source");
  }

  fn log(&self) -> String {
    std::fs::read_to_string(self.dir.join("stderr.log")).unwrap_or_default()
  }

  /// The log once it holds `count` rustc verdicts.
  fn verdicts(&self, count: usize) -> String {
    let deadline = Instant::now() + CEILING;
    while Instant::now() < deadline {
      let log = self.log();
      if log.matches("rustc: ").count() >= count {
        return log;
      }
      std::thread::sleep(Duration::from_millis(25));
    }
    panic!(
      "{count} rustc verdict(s) never arrived within {CEILING:?}; the log:\n{}",
      self.log()
    );
  }
}

#[test]
fn lattice_answers_first_and_rustc_confirms_after() {
  if support::skip_without_rustc("lattice_answers_first_and_rustc_confirms_after") {
    return;
  }
  let checking = Checking::start("order", "conflict.vlt.md", 300);
  let log = checking.verdicts(1);
  let lattice = log
    .find("lattice: 1 finding(s), provisional")
    .unwrap_or_else(|| panic!("a provisional pass first:\n{log}"));
  let rustc = log
    .find("rustc: failed")
    .unwrap_or_else(|| panic!("then rustc's verdict:\n{log}"));
  assert!(lattice < rustc, "Lattice answers before rustc:\n{log}");
  let first = &log[..rustc];
  let after = &log[rustc..];
  assert!(
    first.contains("VLT1004"),
    "Lattice's finding is shown at once:\n{log}"
  );
  assert!(
    !first.contains("E0308"),
    "rustc has not answered yet:\n{log}"
  );
  assert!(after.contains("E0308"), "rustc's verdict:\n{log}");
  assert!(
    after.contains("VLT1004"),
    "rustc failed, so Lattice's finding is confirmed:\n{log}"
  );
}

#[test]
fn a_save_before_rustc_runs_cancels_that_pass() {
  if support::skip_without_rustc("a_save_before_rustc_runs_cancels_that_pass") {
    return;
  }
  let checking = Checking::start("cancel", "clean.vlt.md", 1500);
  checking.verdicts(1);
  let before = checking.log().len();

  checking.save("conflict.vlt.md");
  std::thread::sleep(Duration::from_millis(300));
  checking.save("clean.vlt.md");

  let log = checking.verdicts(2);
  let since = &log[before..];
  assert_eq!(
    since.matches("rustc: ").count(),
    1,
    "one verdict for two saves:\n{since}"
  );
  assert!(
    since.contains("rustc: clean"),
    "the verdict is the last save's:\n{since}"
  );
  assert!(
    since.contains("VLT1004"),
    "the first save still got its Lattice pass:\n{since}"
  );
}
