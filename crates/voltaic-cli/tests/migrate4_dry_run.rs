//! The whole-corpus dry run of the 4.0 default pass (doc 142 §4.3, batch 6 C).
//!
//! `voltaic migrate --dry-run --json` runs over every tracked `.vlt` and `.vlt.md`
//! under a crate's `vlt/` or `tests/`, under `examples/` and under `tests/`, less
//! the files `tools/literate/stay.txt` names (doc 137 §5.3), the fixtures already
//! written in the 4.0 spelling and the rewrites' own fixtures
//! (`migrate4_dry_run/excluded.txt`, each group with its reason), and the
//! `.migrated` pages that are a rewrite's expected output, and every file of a
//! crate whose `seed/GENERATION` line reads `g4`, which has crossed. `tests/golden/` holds
//! only the `.vrs` the examples build to, so `examples/` is its source here.
//!
//! Every refusal must be on the recorded list, `migrate4_dry_run/refusals.txt`,
//! and every entry on the list must still be refused, so the list shrinks as the
//! crates cross (doc 142 §4.3: a crossed crate dry-runs to nothing). An entry's
//! class says why the refusal is expected, and is checked against the reason:
//!
//! - `manual`: the rewrite's design names the shape as a hand edit, and the
//!   reason says so, starting `manual:`;
//! - `unbuilt`: the original does not build, so nothing can be held to its Rust:
//!   a `ui/` or `check/` fixture that is an error on purpose;
//! - `formatter`: the rewritten text is not a formatter fixpoint, a formatter defect
//!   (batch 6 A merged; these are what its formatter still leaves, doc 138 §3.4);
//! - `open`: a refusal no design names as manual, a defect of that rewrite left for
//!   its ticket; `refusals.txt`'s header names the ticket of each rewrite. These are
//!   the dry run's findings, which G1 lists rather than hides.
//!
//! `VOLTAIC_UPDATE=1` rewrites the list from the run, with each refusal's class
//! read off its reason, an entry already `open` kept `open`, and `unexpected` where
//! none fits, and then fails, so the change is reviewed. An `unexpected` entry
//! always fails.
//!
//! The run was the compiler over ~1,450 files, about 13 CPU-minutes with a release
//! binary and five times that with the debug one; with every crate crossed it is
//! ~160, a few minutes. It is ignored by default and
//! is the G1 evidence the integrator runs: `cargo nextest run -p voltaic-cli
//! --test migrate4_dry_run --run-ignored all`. `VOLTAIC_DRY_RUN_BIN` names a
//! (release) binary to use instead of the test's own.

mod isolated_git;

use std::collections::BTreeMap;
use std::io::Write;
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};
use std::sync::Mutex;
use std::sync::atomic::{AtomicUsize, Ordering};

fn root() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("../..")
    .canonicalize()
    .expect("the repository root")
}

fn here(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/migrate4_dry_run")
    .join(name)
}

/// The non-comment lines of a list of extended regular expressions, as one alternation.
fn alternation(path: &Path) -> String {
  let text = std::fs::read_to_string(path).unwrap_or_else(|e| panic!("{}: {e}", path.display()));
  let lines: Vec<&str> = text
    .lines()
    .filter(|line| !line.is_empty() && !line.starts_with('#'))
    .collect();
  assert!(!lines.is_empty(), "{} names nothing", path.display());
  lines.join("|")
}

/// `lines` less those matching `pattern`, by `grep -vE`, as `no_plain_source.rs` reads `stay.txt`.
fn without(lines: &str, pattern: &str) -> String {
  let mut grep = Command::new("grep")
    .args(["-vE", pattern])
    .stdin(Stdio::piped())
    .stdout(Stdio::piped())
    .spawn()
    .expect("grep should run");
  grep
    .stdin
    .take()
    .expect("grep's stdin")
    .write_all(lines.as_bytes())
    .expect("should feed grep");
  let out = grep.wait_with_output().expect("grep should finish");
  assert!(
    out.status.code().is_some_and(|code| code <= 1),
    "grep failed: is a pattern not an extended regular expression?"
  );
  String::from_utf8(out.stdout).expect("paths are UTF-8")
}

fn corpus(root: &Path) -> Vec<String> {
  let listed = isolated_git::git()
    .args(["ls-files", "--", "*.vlt", "*.vlt.md"])
    .current_dir(root)
    .output()
    .expect("git should run");
  assert!(listed.status.success(), "git ls-files failed");
  let all = String::from_utf8(listed.stdout).expect("paths are UTF-8");
  let scoped: String = all
    .lines()
    .filter(|path| {
      let parts: Vec<&str> = path.split('/').collect();
      let in_crate =
        parts.len() > 3 && parts[0] == "crates" && (parts[2] == "vlt" || parts[2] == "tests");
      (in_crate || path.starts_with("examples/") || path.starts_with("tests/"))
        && !path.contains(".migrated.")
    })
    .map(|path| format!("{path}\n"))
    .collect();
  let uncrossed: String = scoped
    .lines()
    .filter(|path| !crossed(root, path))
    .map(|path| format!("{path}\n"))
    .collect();
  let stayed = without(
    &uncrossed,
    &alternation(&root.join("tools/literate/stay.txt")),
  );
  let left = without(&stayed, &alternation(&here("excluded.txt")));
  left.lines().map(str::to_string).collect()
}

/// Whether `path` is in a crate whose `seed/GENERATION` line reads `g4`: a
/// crossed crate is already 4.0 and dry-runs to nothing (doc 142 §4.3, #699),
/// as `voltaic migrate` over a directory leaves it out.
fn crossed(root: &Path, path: &str) -> bool {
  let listed =
    std::fs::read_to_string(root.join("seed/GENERATION")).expect("seed/GENERATION should read");
  let mut parts = path.split('/');
  if parts.next() != Some("crates") {
    return false;
  }
  let Some(name) = parts.next() else {
    return false;
  };
  listed.lines().any(|line| {
    let words: Vec<&str> = line.split_whitespace().collect();
    !line.starts_with('#') && words.len() >= 3 && words[0] == name && words[2] == "g4"
  })
}

/// The rewrite that refused a file and its reason, or `None` when the pass went through.
fn refusal(binary: &Path, root: &Path, path: &str) -> Option<(String, String)> {
  let out = Command::new(binary)
    .args(["migrate", "--dry-run", "--json", path])
    .current_dir(root)
    .output()
    .expect("voltaic should run");
  let text = String::from_utf8_lossy(&out.stdout);
  let report: serde_json::Value = serde_json::from_str(&text).unwrap_or_else(|e| {
    panic!(
      "{path}: no JSON report ({e}); stderr:\n{}",
      String::from_utf8_lossy(&out.stderr)
    )
  });
  let refused = report["files"]
    .as_array()?
    .iter()
    .find_map(|file| file["refused"].as_str())?
    .to_string();
  let rewrite = refused
    .strip_prefix("the 4.0 rewrite `")
    .and_then(|rest| rest.split('`').next())
    .unwrap_or("migrate")
    .to_string();
  let reason = match refused.split_once("refused") {
    Some((_, rest)) if rewrite != "migrate" => rest
      .trim_start_matches(|c: char| c != ':')
      .trim_start_matches(':')
      .trim()
      .to_string(),
    _ => refused.clone(),
  };
  Some((rewrite, reason))
}

/// The class a reason reads as, `unexpected` when none fits.
fn class_of(reason: &str) -> &'static str {
  if reason.starts_with("manual:") {
    "manual"
  } else if reason.contains("formatter fixpoint") {
    "formatter"
  } else if reason.starts_with("the original does not compile")
    || reason.starts_with("the file does not build")
    || reason.starts_with("the file does not parse")
  {
    "unbuilt"
  } else {
    "unexpected"
  }
}

/// Whether a listed class accounts for a reason: its own class, or `open` for one
/// that reads as no class at all.
fn listed_as(class: &str, reason: &str) -> bool {
  let read = class_of(reason);
  class != "unexpected" && (class == read || (class == "open" && read == "unexpected"))
}

/// The recorded list: `<rewrite> <class> <path>` per line, keyed by path.
fn recorded() -> BTreeMap<String, (String, String)> {
  let text = std::fs::read_to_string(here("refusals.txt")).expect("refusals.txt should read");
  let mut out = BTreeMap::new();
  for line in text
    .lines()
    .filter(|line| !line.is_empty() && !line.starts_with('#'))
  {
    let mut words = line.splitn(3, ' ');
    let (Some(rewrite), Some(class), Some(path)) = (words.next(), words.next(), words.next())
    else {
      panic!("refusals.txt: `{line}` is not `<rewrite> <class> <path>`");
    };
    out.insert(path.to_string(), (rewrite.to_string(), class.to_string()));
  }
  out
}

#[test]
#[ignore = "the whole-corpus dry run takes ~65 CPU-minutes in a debug build; the integrator runs it with --run-ignored all"]
fn the_dry_run_refuses_exactly_the_recorded_files() {
  let root = root();
  let binary = std::env::var_os("VOLTAIC_DRY_RUN_BIN")
    .map(PathBuf::from)
    .unwrap_or_else(|| PathBuf::from(env!("CARGO_BIN_EXE_voltaic")));
  let files = corpus(&root);
  // A floor against a walk that found nothing, not a count: each crossed crate
  // leaves the corpus (#699). voltaic-driver's crossing took it below 1,000, to 877,
  // and with every crate marked `g4` only `examples/` and `tests/` are left, ~160.
  assert!(
    files.len() > 100,
    "only {} files in the corpus",
    files.len()
  );

  let next = AtomicUsize::new(0);
  let found: Mutex<BTreeMap<String, (String, String)>> = Mutex::new(BTreeMap::new());
  let workers = std::thread::available_parallelism().map_or(4, |n| n.get());
  std::thread::scope(|scope| {
    for _ in 0..workers {
      scope.spawn(|| {
        loop {
          let at = next.fetch_add(1, Ordering::Relaxed);
          let Some(path) = files.get(at) else { break };
          if let Some(refused) = refusal(&binary, &root, path) {
            found.lock().expect("the map").insert(path.clone(), refused);
          }
        }
      });
    }
  });
  let found = found.into_inner().expect("the map");

  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    let head = std::fs::read_to_string(here("refusals.txt")).unwrap_or_default();
    let mut text: String = head
      .lines()
      .take_while(|line| line.starts_with('#') || line.is_empty())
      .map(|line| format!("{line}\n"))
      .collect();
    let before = recorded();
    for (path, (rewrite, reason)) in &found {
      let class = match (class_of(reason), before.get(path)) {
        ("unexpected", Some((was, class))) if was == rewrite && class == "open" => "open",
        (class, _) => class,
      };
      text.push_str(&format!("{rewrite} {class} {path}\n"));
    }
    std::fs::write(here("refusals.txt"), text).expect("should write refusals.txt");
    panic!(
      "rewrote refusals.txt from {} refusals: review it",
      found.len()
    );
  }

  let listed = recorded();
  let mut problems = Vec::new();
  for (path, (rewrite, reason)) in &found {
    match listed.get(path) {
      None => problems.push(format!(
        "refused, not on the list: {path}: `{rewrite}`: {reason}"
      )),
      Some((want, _)) if want != rewrite => problems.push(format!(
        "{path}: refused by `{rewrite}`, listed for `{want}`: {reason}"
      )),
      Some((_, class)) if !listed_as(class, reason) => problems.push(format!(
        "{path}: listed as `{class}`, but `{rewrite}` says: {reason}"
      )),
      Some(_) => {}
    }
  }
  for (path, (rewrite, _)) in &listed {
    if !found.contains_key(path) && files.contains(path) {
      problems.push(format!(
        "listed but no longer refused, remove it: {rewrite} {path}"
      ));
    }
    if !files.contains(path) {
      problems.push(format!("listed but not in the corpus: {path}"));
    }
  }
  assert!(
    problems.is_empty(),
    "{} of {} files differ from migrate4_dry_run/refusals.txt:\n{}",
    problems.len(),
    files.len(),
    problems.join("\n")
  );
}
