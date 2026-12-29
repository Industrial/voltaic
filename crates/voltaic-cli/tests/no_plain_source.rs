//! The only plain `.vlt` files left are the ones `tools/literate/stay.txt` names
//! (doc 137 §8, step 6; Industrial/voltaic#488's *Done when*).
//!
//! Every other source is a literate `.vlt.md` page. A file that has to stay plain
//! gets a line in `stay.txt` with its reason, which is also the list
//! `tools/literate/convert.sh` skips when it walks a directory, so the gate and
//! the tool cannot disagree about what stays.
//!
//! The list's lines are extended regular expressions, matched by `grep -E`
//! exactly as `convert.sh` matches them, so no second regex dialect is involved.

mod isolated_git;

use std::io::Write;
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};

fn root() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("../..")
}

/// The `stay.txt` lines joined into one alternation, comments and blanks dropped.
fn stay_pattern(root: &Path) -> String {
  let text = std::fs::read_to_string(root.join("tools/literate/stay.txt"))
    .expect("tools/literate/stay.txt should read");
  let lines: Vec<&str> = text
    .lines()
    .filter(|line| !line.is_empty() && !line.starts_with('#'))
    .collect();
  assert!(!lines.is_empty(), "stay.txt should name at least one file");
  lines.join("|")
}

#[test]
fn no_plain_source_outside_the_list() {
  let root = root();
  let listed = isolated_git::git()
    .args(["ls-files", "--", "*.vlt"])
    .current_dir(&root)
    .output()
    .expect("git should run");
  assert!(listed.status.success(), "git ls-files failed");
  if listed.stdout.is_empty() {
    return;
  }
  let mut grep = Command::new("grep")
    .args(["-vE", &stay_pattern(&root)])
    .stdin(Stdio::piped())
    .stdout(Stdio::piped())
    .spawn()
    .expect("grep should run");
  grep
    .stdin
    .take()
    .expect("grep's stdin")
    .write_all(&listed.stdout)
    .expect("should feed grep");
  let out = grep.wait_with_output().expect("grep should finish");
  assert!(
    out.status.code().is_some_and(|code| code <= 1),
    "grep failed: is a line of stay.txt not an extended regular expression?"
  );
  let strays = String::from_utf8_lossy(&out.stdout);
  assert!(
    strays.trim().is_empty(),
    "these plain .vlt files are neither literate nor named in tools/literate/stay.txt; \
     convert them with tools/literate/convert.sh, or add a line with the reason they \
     stay plain:\n{strays}"
  );
}
