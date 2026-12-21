//! `@voltaic::provide`: types generated from a schema file, before Lattice.
//!
//! Industrial/voltaic#149, doc 124 (`docs/124 - 126 - Type Providers.md`).
//! `@voltaic::provide "schema/app.sql"` above `module db` fills the module with
//! one `data` per `CREATE TABLE` and `CREATE TYPE … AS ENUM` of the schema. The
//! provider is built in, with a closed table of formats, and runs no user code.
//!
//! What is pinned here:
//!
//! 1. each program under `tests/provide/` emits exactly its golden `.vrs` and,
//!    compiled with plain rustc, prints its `.stdout`;
//! 2. the schema's content is part of the cache key, so editing the schema
//!    alone makes the next `compile_dir` a miss and changes the output, and
//!    the schema is among the inputs a build script reruns on;
//! 3. a path that leaves the repository through `..` is refused.
//!
//! The refusals, `VLT0180` to `VLT0184`, are UI cases (`tests/ui/provide_*`),
//! and `watch`'s interest in a `.sql` file is a unit test in `watch_command.vlt`.

mod support;

use std::cell::RefCell;
use std::path::{Path, PathBuf};
use std::process::Command;
use voltaic_driver::CacheReporter;

fn corpus_dir() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/provide")
}

fn corpus() -> Vec<PathBuf> {
  let mut found: Vec<PathBuf> = std::fs::read_dir(corpus_dir())
    .expect("should read tests/provide")
    .map(|e| e.expect("should read an entry").path())
    .filter(|p| p.extension().is_some_and(|x| x == "vlt"))
    .collect();
  found.sort();
  found
}

#[test]
fn every_provided_program_matches_its_golden_and_runs() {
  let updating = std::env::var_os("VOLTAIC_UPDATE").is_some();
  let cases = corpus();
  assert!(!cases.is_empty(), "tests/provide/ should hold a program");
  for source in cases {
    let case = support::transpile_path(&source);
    let golden = source.with_extension("vrs");
    let stdout = source.with_extension("stdout");
    if updating {
      std::fs::write(&golden, &case.rust).expect("should write the golden");
      std::fs::write(&stdout, case.run()).expect("should write the expectation");
      continue;
    }
    let expected = std::fs::read_to_string(&golden)
      .unwrap_or_else(|e| panic!("{} needs a golden ({e})", source.display()));
    assert_eq!(
      case.rust,
      expected,
      "{}: the provided types changed",
      source.display()
    );
    let printed = std::fs::read_to_string(&stdout).expect("a .stdout");
    assert_eq!(
      case.run(),
      printed,
      "{} printed something else",
      source.display()
    );
  }
  assert!(
    !updating,
    "expectations rewritten; review the diff and re-run without VOLTAIC_UPDATE"
  );
}

struct Collect(RefCell<Vec<bool>>);

impl CacheReporter for Collect {
  fn report(&self, _label: &str, hit: bool) {
    self.0.borrow_mut().push(hit);
  }
}

/// A scratch repository holding a copy of `tests/provide/app.vlt` and its
/// schema, removed on drop.
struct Scratch {
  root: PathBuf,
}

impl Scratch {
  fn new(tag: &str) -> Self {
    let root = std::env::temp_dir().join(format!("voltaic-provide-{tag}-{}", std::process::id()));
    std::fs::remove_dir_all(&root).ok();
    std::fs::create_dir_all(root.join(".git")).expect("should create the repository marker");
    std::fs::create_dir_all(root.join("src")).expect("should create src");
    std::fs::create_dir_all(root.join("out")).expect("should create out");
    std::fs::copy(corpus_dir().join("app.vlt"), root.join("src/app.vlt"))
      .expect("should copy the program");
    std::fs::copy(corpus_dir().join("app.sql"), root.join("src/app.sql"))
      .expect("should copy the schema");
    Self { root }
  }

  fn compile(&self) -> (String, Vec<bool>, Vec<PathBuf>) {
    let reporter = Collect(RefCell::new(Vec::new()));
    let compiled =
      voltaic_driver::compile_dir_with(&self.root.join("src"), &self.root.join("out"), &reporter)
        .expect("the program should compile");
    let rust = std::fs::read_to_string(&compiled.outputs[0]).expect("should read the output");
    (rust, reporter.0.into_inner(), compiled.inputs)
  }
}

impl Drop for Scratch {
  fn drop(&mut self) {
    std::fs::remove_dir_all(&self.root).ok();
  }
}

#[test]
fn editing_the_schema_alone_misses_the_cache() {
  let scratch = Scratch::new("cache");
  let first = scratch.compile();
  let again = scratch.compile();
  assert_eq!(
    again.1,
    vec![true],
    "an unchanged program and schema should be a hit"
  );
  assert_eq!(first.0, again.0);
  assert!(
    first.2.iter().any(|p| p.ends_with("app.sql")),
    "the schema should be an input a build script reruns on: {:?}",
    first.2
  );
  let schema = scratch.root.join("src/app.sql");
  let text = std::fs::read_to_string(&schema).expect("should read the schema");
  std::fs::write(
    &schema,
    text.replace("email varchar(320),", "email varchar(320) NOT NULL,"),
  )
  .expect("should edit the schema");
  let edited = scratch.compile();
  assert_eq!(
    edited.1,
    vec![false],
    "a changed schema should miss the cache"
  );
  assert!(
    edited.0.contains("pub email: String,"),
    "the edit should reach the output:\n{}",
    edited.0
  );
}

#[test]
fn a_path_out_of_the_repository_is_refused() {
  let scratch = Scratch::new("escape");
  let inner = scratch.root.join("repo");
  std::fs::create_dir_all(inner.join(".git")).expect("should create an inner repository");
  let program = std::fs::read_to_string(scratch.root.join("src/app.vlt")).expect("should read");
  let source = inner.join("app.vlt");
  std::fs::write(
    &source,
    program.replace("\"app.sql\"", "\"../src/app.sql\""),
  )
  .expect("should write the escaping program");
  let out = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("build")
    .arg(&source)
    .args(["--plain", "-o"])
    .arg(inner.join("app.vrs"))
    .output()
    .expect("should run the voltaic binary");
  assert!(
    !out.status.success(),
    "a schema outside the repository should be refused"
  );
  let stderr = String::from_utf8_lossy(&out.stderr);
  assert!(stderr.contains("error[VLT0181]"), "{stderr}");
  assert!(stderr.contains("leads outside the repository"), "{stderr}");
}
