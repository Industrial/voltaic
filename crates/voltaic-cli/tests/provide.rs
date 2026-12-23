//! `@voltaic::provide`: types generated from a schema file, before Lattice.
//!
//! Industrial/voltaic#149, doc 124 (`docs/124 - 126 - Type Providers.md`).
//! `@voltaic::provide "schema/app.sql"` above `module db` fills the module with
//! one `data` per `CREATE TABLE` and `CREATE TYPE … AS ENUM` of the schema. The
//! provider is built in, with a closed table of formats, and runs no user code.
//! The formats are SQL DDL in a `.sql` file (`app`), a directory of `.sql`
//! migrations applied in name order (`ledger`), and JSON Schema in a `.json`
//! file (`events`).
//!
//! What is pinned here:
//!
//! 1. each program under `tests/provide/` emits exactly its golden `.vrs` and,
//!    compiled with plain rustc, prints its `.stdout`;
//! 2. the schema's content is part of the cache key, so editing the schema
//!    alone makes the next `compile_dir` a miss and changes the output, and
//!    the schema is among the inputs a build script reruns on;
//! 3. a path that leaves the repository through `..` is refused, and so is a
//!    migration that is a symbolic link out of its directory;
//! 4. a new migration in a provided directory, and an edit to a JSON Schema,
//!    each miss the cache and change the output;
//! 5. `voltaic sig` lists what the provider generated, beside the module's
//!    written members, as `tests/provide/<stem>.members` says.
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
    .filter(|p| support::is_source(p))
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
    let golden = support::beside(&source, "vrs");
    let stdout = support::beside(&source, "stdout");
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

/// A scratch repository holding a copy of `tests/provide/app.vlt.md` and its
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
    let made = Self { root };
    made.take("app.vlt.md");
    made.take("app.sql");
    made
  }

  /// A scratch repository holding one other program of the corpus and the
  /// files it provides from.
  fn holding(tag: &str, program: &str, schemas: &[&str]) -> Self {
    let made = Self::new(tag);
    std::fs::remove_file(made.root.join("src/app.vlt.md"))
      .expect("should drop the default program");
    made.take(program);
    for schema in schemas {
      made.take(schema);
    }
    made
  }

  fn take(&self, name: &str) {
    let to = self.root.join("src").join(name);
    std::fs::create_dir_all(to.parent().expect("a parent")).expect("should create it");
    std::fs::copy(corpus_dir().join(name), &to)
      .unwrap_or_else(|e| panic!("should copy {name}: {e}"));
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
  let program = std::fs::read_to_string(scratch.root.join("src/app.vlt.md")).expect("should read");
  let source = inner.join("app.vlt.md");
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

#[test]
fn a_new_migration_misses_the_cache_and_is_an_input() {
  let scratch = Scratch::holding(
    "migrations",
    "ledger.vlt.md",
    &[
      "ledger/001_init.sql",
      "ledger/002_widen.sql",
      "ledger/010_rename.sql",
    ],
  );
  let first = scratch.compile();
  assert_eq!(
    scratch.compile().1,
    vec![true],
    "unchanged migrations should be a hit"
  );
  for migration in ["001_init.sql", "002_widen.sql", "010_rename.sql"] {
    assert!(
      first.2.iter().any(|p| p.ends_with(migration)),
      "{migration} should be an input a build script reruns on: {:?}",
      first.2
    );
  }
  std::fs::copy(
    corpus_dir().join("later/011_closed.sql"),
    scratch.root.join("src/ledger/011_closed.sql"),
  )
  .expect("should add a migration");
  let added = scratch.compile();
  assert_eq!(
    added.1,
    vec![false],
    "a new migration should miss the cache"
  );
  assert!(
    added.0.contains("pub closed: bool,"),
    "the new migration should reach the output:\n{}",
    added.0
  );
}

#[test]
fn editing_a_json_schema_alone_misses_the_cache() {
  let scratch = Scratch::holding("json", "events.vlt.md", &["events.json"]);
  let first = scratch.compile();
  assert_eq!(
    scratch.compile().1,
    vec![true],
    "an unchanged schema should be a hit"
  );
  assert!(
    first.2.iter().any(|p| p.ends_with("events.json")),
    "the schema should be an input: {:?}",
    first.2
  );
  let schema = scratch.root.join("src/events.json");
  let text = std::fs::read_to_string(&schema).expect("should read the schema");
  let required = "\"required\": [\"name\"]";
  assert!(text.contains(required), "the fixture changed shape");
  std::fs::write(
    &schema,
    text.replace(required, "\"required\": [\"name\", \"admin\"]"),
  )
  .expect("should edit the schema");
  let edited = scratch.compile();
  assert_eq!(
    edited.1,
    vec![false],
    "a changed schema should miss the cache"
  );
  assert!(
    !edited.0.contains("pub admin: Option<bool>,"),
    "the edit should reach the output:\n{}",
    edited.0
  );
}

#[cfg(unix)]
#[test]
fn a_migration_linked_from_outside_its_directory_is_refused() {
  let scratch = Scratch::holding("link", "ledger.vlt.md", &["ledger/001_init.sql"]);
  let outside = scratch.root.join("elsewhere.sql");
  std::fs::copy(corpus_dir().join("ledger/002_widen.sql"), &outside)
    .expect("should write a file outside the directory");
  std::os::unix::fs::symlink(&outside, scratch.root.join("src/ledger/002_widen.sql"))
    .expect("should link it in");
  let source = scratch.root.join("src/ledger.vlt.md");
  let out = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("build")
    .arg(&source)
    .args(["--plain", "-o"])
    .arg(scratch.root.join("out/ledger.vrs"))
    .output()
    .expect("should run the voltaic binary");
  assert!(
    !out.status.success(),
    "a migration linked from outside should be refused"
  );
  let stderr = String::from_utf8_lossy(&out.stderr);
  assert!(stderr.contains("error[VLT0181]"), "{stderr}");
  assert!(stderr.contains("symbolic link out of"), "{stderr}");
}

#[test]
fn sig_lists_what_the_provider_generated() {
  let updating = std::env::var_os("VOLTAIC_UPDATE").is_some();
  for source in corpus() {
    let out = Command::new(env!("CARGO_BIN_EXE_voltaic"))
      .arg("sig")
      .arg(source.file_name().expect("a name"))
      .current_dir(corpus_dir())
      .output()
      .expect("should run the voltaic binary");
    assert!(
      out.status.success(),
      "`voltaic sig` failed on {}:\n{}",
      source.display(),
      String::from_utf8_lossy(&out.stderr)
    );
    let listed = String::from_utf8_lossy(&out.stdout).to_string();
    let expectation = support::beside(&source, "members");
    if updating {
      std::fs::write(&expectation, &listed).expect("should write the expectation");
      continue;
    }
    let expected = std::fs::read_to_string(&expectation)
      .unwrap_or_else(|e| panic!("{} needs a listing ({e})", source.display()));
    assert_eq!(
      listed,
      expected,
      "{}: `voltaic sig` listed something else",
      source.display()
    );
    let json = Command::new(env!("CARGO_BIN_EXE_voltaic"))
      .args(["sig", "--json"])
      .arg(source.file_name().expect("a name"))
      .current_dir(corpus_dir())
      .output()
      .expect("should run the voltaic binary");
    let document: serde_json::Value =
      serde_json::from_slice(&json.stdout).expect("`sig --json` should print JSON");
    let members = document["files"][0]["members"]
      .as_array()
      .expect("the file should list its module members");
    // A function written inside the module is a definition, not a provided member (#603).
    let module_definitions = document["files"][0]["definitions"]
      .as_array()
      .map_or(0, |all| {
        all
          .iter()
          .filter(|d| d["name"].as_str().is_some_and(|n| n.contains("::")))
          .count()
      });
    assert_eq!(
      members.len() + module_definitions,
      expected.lines().filter(|l| l.contains("::")).count(),
      "{}: `sig --json` and `sig` should list the same members",
      source.display()
    );
  }
  assert!(
    !updating,
    "expectations rewritten; review the diff and re-run without VOLTAIC_UPDATE"
  );
}
