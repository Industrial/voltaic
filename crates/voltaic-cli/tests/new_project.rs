//! `voltaic new` creates a project that builds, tests and runs under plain Cargo.
//!
//! Industrial/voltaic#37, doc 86 §8.9. The template is the tree under
//! `crates/voltaic-cli/template/`, embedded in the binary file by file. These
//! tests create it from the built binary and then hand it to real Cargo, so the
//! template cannot rot: a surface change that breaks `src/app.vlt`, or a driver
//! change that breaks `build.rs`, fails here.
//!
//! The project pins `voltaic-driver` and `voltaic-diag` to this compiler's
//! version on crates.io. The build here patches both to this tree's crates,
//! which is what a release will publish, so the check runs before the release
//! rather than after it.

mod support;

use std::path::{Path, PathBuf};
use std::process::Command;

fn workspace() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("../..")
}

fn template() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("template")
}

/// A fresh, empty scratch directory for one test.
fn scratch(test: &str) -> PathBuf {
  let dir = Path::new(env!("CARGO_TARGET_TMPDIR"))
    .join("new_project")
    .join(test);
  if dir.exists() {
    std::fs::remove_dir_all(&dir).expect("should clear the scratch directory");
  }
  std::fs::create_dir_all(&dir).expect("should create the scratch directory");
  dir
}

fn voltaic_new(target: &Path) -> std::process::Output {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("new")
    .arg(target)
    .output()
    .expect("should run the voltaic binary")
}

/// Every file of the template, relative to the template's root.
fn template_files(dir: &Path, root: &Path, out: &mut Vec<PathBuf>) {
  for entry in std::fs::read_dir(dir).expect("should read the template") {
    let path = entry.expect("should read a template entry").path();
    if path.is_dir() {
      template_files(&path, root, out);
    } else {
      out.push(
        path
          .strip_prefix(root)
          .expect("under the root")
          .to_path_buf(),
      );
    }
  }
}

/// `cargo` in the created project, with the outer build's environment removed
/// (see `cargo_project.rs` for why) and the two Voltaic crates patched to this
/// tree.
fn cargo(project: &Path, args: &[&str]) -> std::process::Output {
  let cargo = support::cargo_path().expect("caller should check skip_without_cargo");
  let mut command = Command::new(cargo);
  command.current_dir(project);
  for name in ["voltaic-driver", "voltaic-diag"] {
    let path = workspace().join("crates").join(name);
    command.arg("--config").arg(format!(
      "patch.crates-io.{name}.path = {:?}",
      path.display().to_string()
    ));
  }
  command.args(args);

  for (key, _) in std::env::vars_os() {
    let name = key.to_string_lossy();
    if name.starts_with("CARGO") || name.starts_with("RUST") {
      command.env_remove(&key);
    }
  }
  command.env("RUSTC", support::rustc());

  command
    .output()
    .expect("should run cargo in the created project")
}

#[test]
fn it_writes_every_template_file_with_the_placeholders_filled() {
  let target = scratch("writes").join("demo");
  let out = voltaic_new(&target);
  assert!(
    out.status.success(),
    "voltaic new should succeed:\n{}",
    String::from_utf8_lossy(&out.stderr)
  );

  let mut files = Vec::new();
  template_files(&template(), &template(), &mut files);
  assert!(!files.is_empty(), "the template should have files");
  for relative in files {
    let source =
      std::fs::read_to_string(template().join(&relative)).expect("should read the template file");
    let written_as = match relative.to_str() {
      Some("Cargo.toml.in") => PathBuf::from("Cargo.toml"),
      Some("gitignore") => PathBuf::from(".gitignore"),
      _ => relative.clone(),
    };
    let written = std::fs::read_to_string(target.join(&written_as))
      .unwrap_or_else(|e| panic!("{} was not written: {e}", written_as.display()));
    let expected = source
      .replace("{{name}}", "demo")
      .replace("{{voltaic_version}}", env!("CARGO_PKG_VERSION"));
    assert_eq!(written, expected, "{}", written_as.display());
    assert!(
      !written.contains("{{"),
      "{} still holds a placeholder",
      written_as.display()
    );
  }
}

#[test]
fn it_refuses_a_directory_that_is_not_empty() {
  let target = scratch("refuses");
  let marker = target.join("keep.txt");
  std::fs::write(&marker, "mine").expect("should write the marker");

  let out = voltaic_new(&target);
  let stderr = String::from_utf8_lossy(&out.stderr);
  assert!(
    !out.status.success(),
    "a non-empty directory should be refused"
  );
  assert!(stderr.contains("not empty"), "{stderr}");
  let left: Vec<_> = std::fs::read_dir(&target)
    .expect("should read the directory")
    .collect();
  assert_eq!(
    left.len(),
    1,
    "nothing should have been written beside the marker"
  );
}

#[test]
fn it_refuses_a_name_cargo_would_refuse() {
  let target = scratch("name").join("1st");
  let out = voltaic_new(&target);
  assert!(!out.status.success(), "a leading digit should be refused");
  assert!(!target.exists(), "nothing should have been created");
}

/// The commands of the book's chapter, `www/src/tour/new-project.md`: the
/// lines of its first `bash` block.
fn chapter_commands() -> Vec<String> {
  let page = workspace().join("www/src/tour/new-project.md");
  let text = std::fs::read_to_string(&page).expect("should read the chapter");
  let block = text
    .split("```bash\n")
    .nth(1)
    .and_then(|rest| rest.split("```").next())
    .expect("the chapter should open with a bash block");
  block
    .lines()
    .map(str::trim)
    .filter(|l| !l.is_empty())
    .map(str::to_string)
    .collect()
}

/// The ticket's acceptance criterion, and the book's: the chapter's own
/// commands are what this test runs, in the chapter's order, so the chapter
/// cannot tell a reader to type something that does not work. `voltaic` is
/// the built binary and `cargo` has the two crates patched to this tree;
/// nothing else is allowed in the block.
#[test]
fn the_created_project_tests_and_runs_under_cargo() {
  if support::skip_without_rustc("the_created_project_tests_and_runs_under_cargo")
    || support::skip_without_cargo("the_created_project_tests_and_runs_under_cargo")
  {
    return;
  }
  let commands = chapter_commands();
  assert!(
    commands.len() >= 4,
    "the chapter should create, enter, test and run the project: {commands:?}"
  );
  let mut here = scratch("runs");
  let mut last = Vec::new();
  for line in &commands {
    let words: Vec<&str> = line.split_whitespace().collect();
    let done = match words.as_slice() {
      ["cd", dir] => {
        here = here.join(dir);
        assert!(
          here.is_dir(),
          "`{line}`: {} is not a directory",
          here.display()
        );
        continue;
      }
      ["voltaic", rest @ ..] => Command::new(env!("CARGO_BIN_EXE_voltaic"))
        .args(rest)
        .current_dir(&here)
        .output()
        .expect("should run the voltaic binary"),
      ["cargo", rest @ ..] => {
        let mut args = rest.to_vec();
        args.push("--quiet");
        cargo(&here, &args)
      }
      _ => panic!("the chapter's `{line}` is not a command this test knows how to run"),
    };
    assert!(
      done.status.success(),
      "the chapter's `{line}` should succeed:\n{}\n{}",
      String::from_utf8_lossy(&done.stdout),
      String::from_utf8_lossy(&done.stderr)
    );
    last = done.stdout;
  }

  let expected = std::fs::read_to_string(
    Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/new_project/run.stdout"),
  )
  .expect("should read the expected output");
  assert_eq!(String::from_utf8_lossy(&last), expected);

  let page = std::fs::read_to_string(workspace().join("www/src/tour/new-project.md"))
    .expect("should read the chapter");
  assert!(
    page.contains(&format!("```text\n{expected}```")),
    "the chapter should show what the last command prints, `{}`",
    expected.trim_end()
  );
}
