//! Industrial/voltaic#45: `voltaic sig --import` reads a dependency's rustdoc
//! JSON into a signature file, and Lattice reads that file at a call into the
//! dependency (`docs/112 - 114 - Dependency Signatures.md`).
//!
//! # The corpus, `tests/rustdoc/`
//!
//! - `probe/` is the dependency, one item per row of doc 112 §3's mapping.
//! - `probe.json` is its rustdoc JSON, made by `regenerate.sh` with the nightly
//!   `devenv.nix` pins. CI has no nightly, so the JSON is committed and every test
//!   here reads it rather than running rustdoc.
//! - `probe.imported` is what the import writes from it, as `probe-0.1.0-61.vlt.sig`
//!   (not committed under that name: `sidecars_current.rs` reads every `.vlt.sig`).
//! - `use.vlt.md` calls into `probe`, `app.lock` is the lock file of a project that
//!   depends on it, and `use.stdout` / `use_without.stdout` / `use.vrs` are what
//!   `sig` prints and `build` writes with and without the imported signatures.
//! - `old_format.json` and `.stderr`: a format this voltaic does not read.
//! - `wired.vlt.md` is leaf 45e: `wired.emitted` is the sidecar `sig --emit` writes
//!   with the cache, and `wired_require.stderr` / `wired_require_without.stderr`
//!   what `--require-signatures` says with and without it.
//!
//! The project cases run in a scratch directory, because the cache lives under
//! `target/`, which git ignores.

use std::path::{Path, PathBuf};
use std::process::{Command, Output};

fn corpus() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/rustdoc")
}

fn scratch(tag: &str) -> PathBuf {
  let dir = std::env::temp_dir().join(format!("voltaic-sig-import-{}-{tag}", std::process::id()));
  std::fs::remove_dir_all(&dir).ok();
  std::fs::create_dir_all(&dir).expect("should make a scratch directory");
  dir
}

fn voltaic(dir: &Path, args: &[&str]) -> Output {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(args)
    .current_dir(dir)
    .env_remove("VOLTAIC_RUSTDOC_TOOLCHAIN")
    .output()
    .expect("should run the voltaic binary")
}

fn expect(name: &str, actual: &str) {
  let path = corpus().join(name);
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&path, actual).expect("should write the expectation");
    panic!("{} rewritten; review it and run again", path.display());
  }
  let expected = std::fs::read_to_string(&path).unwrap_or_else(|e| {
    panic!(
      "{} is missing ({e}); run with VOLTAIC_UPDATE=1",
      path.display()
    )
  });
  assert_eq!(actual, expected, "{name} differs");
}

/// A project that depends on `probe`: its lock file and `use.vlt.md`, and the
/// imported signatures in the cache when `cached` says so.
fn project(tag: &str, cached: bool) -> PathBuf {
  let root = scratch(tag);
  std::fs::copy(corpus().join("app.lock"), root.join("Cargo.lock")).expect("should copy the lock");
  for source in [
    "use.vlt.md",
    "methods.vlt.md",
    "from_join.vlt.md",
    "wired.vlt.md",
    "generic.vlt.md",
    "propagate.vlt.md",
    "provided.vlt.md",
    "borrow_inferred.vlt.md",
  ] {
    std::fs::copy(corpus().join(source), root.join(source)).expect("should copy the source");
  }
  if cached {
    let sigs = root.join("target/voltaic/sigs");
    std::fs::create_dir_all(&sigs).expect("should make the cache");
    let name = "probe-0.1.0-61.vlt.sig";
    std::fs::copy(corpus().join("probe.imported"), sigs.join(name))
      .expect("should copy the signatures");
  }
  root
}

#[test]
fn the_pinned_crate_reads_the_format_the_driver_names() {
  assert_eq!(
    rustdoc_types::FORMAT_VERSION,
    voltaic_driver::RUSTDOC_FORMAT,
    "rustdoc-types and RUSTDOC_FORMAT must move together, with the nightly devenv.nix pins"
  );
}

#[test]
fn rustdoc_json_imports_as_the_recorded_signature_file() {
  let out_dir = scratch("convert");
  let json = corpus().join("probe.json");
  let out = voltaic(
    &out_dir,
    &[
      "sig",
      "--import",
      "--out",
      ".",
      json.to_str().expect("a UTF-8 path"),
    ],
  );
  assert!(
    out.status.success(),
    "the import should succeed: {}",
    String::from_utf8_lossy(&out.stderr)
  );
  let written = std::fs::read_to_string(out_dir.join("probe-0.1.0-61.vlt.sig"))
    .expect("the import should name its file by crate, version and format");
  expect("probe.imported", &written);
}

/// #681 item 2: with the standard library's file beside it, a dependency's
/// iterator takes `Iterator`'s provided methods from the templates that file
/// carries, and its `implements` row names the trait by its `std` path.
/// `std_traits.imported` is the real import's three templates `Countdown` uses.
#[test]
fn a_dependency_iterator_takes_the_provided_methods_of_the_standard_trait() {
  let out_dir = scratch("convert-std-traits");
  std::fs::copy(
    corpus().join("std_traits.imported"),
    out_dir.join("std-1.99.0-nightly-1a98b1e13-61.vlt.sig"),
  )
  .expect("should copy the standard library's templates");
  let json = corpus().join("probe.json");
  let out = voltaic(
    &out_dir,
    &[
      "sig",
      "--import",
      "--out",
      ".",
      json.to_str().expect("a UTF-8 path"),
    ],
  );
  assert!(
    out.status.success(),
    "the import should succeed: {}",
    String::from_utf8_lossy(&out.stderr)
  );
  let written = std::fs::read_to_string(out_dir.join("probe-0.1.0-61.vlt.sig"))
    .expect("the import should name its file by crate, version and format");
  expect("probe_traits.imported", &written);
}

/// The other half of #681 item 2: a program calling a provided method on a
/// dependency's iterator takes its type from the row the import filled, and
/// keeps a hole with the row missing.
#[test]
fn a_provided_method_of_a_dependency_iterator_types_its_caller() {
  traits_signature("traits", "probe_traits.imported", "traits.stdout");
}

#[test]
fn without_the_filled_row_the_provided_method_leaves_a_hole() {
  traits_signature("traits-without", "probe.imported", "traits_without.stdout");
}

fn traits_signature(tag: &str, imported: &str, expected: &str) {
  let root = scratch(tag);
  std::fs::copy(corpus().join("app.lock"), root.join("Cargo.lock")).expect("should copy the lock");
  std::fs::copy(corpus().join("traits.vlt.md"), root.join("traits.vlt.md"))
    .expect("should copy the source");
  let sigs = root.join("target/voltaic/sigs");
  std::fs::create_dir_all(&sigs).expect("should make the cache");
  std::fs::copy(corpus().join(imported), sigs.join("probe-0.1.0-61.vlt.sig"))
    .expect("should copy the signatures");
  let out = voltaic(&root, &["sig", "traits.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  expect(expected, &String::from_utf8_lossy(&out.stdout));
}

#[test]
fn an_item_with_no_rank_1_image_is_left_out_rather_than_guessed() {
  let text =
    std::fs::read_to_string(corpus().join("probe.imported")).expect("should read the signatures");
  for opaque in ["lazily", "shown", "later", "first", "exists", "halt"] {
    assert!(
      !text
        .lines()
        .any(|line| line.starts_with(&format!("{opaque} "))),
      "`{opaque}` cannot be mapped, so it must be absent:\n{text}"
    );
  }
  assert!(
    text.contains("Point.norm method\n"),
    "a method is listed as a member:\n{text}"
  );
  assert!(
    !text.contains("Point.area :"),
    "two traits give `Point` an `area`, so it stays untyped:\n{text}"
  );
}

/// #45: what slice 1 left opaque and now maps. An `impl Fn` argument, or a
/// variable bound by one, is an arrow; a member of a generic type is written
/// with the type's variables by position; `Self::Item` is the impl's own.
#[test]
fn a_closure_argument_a_generic_member_and_an_impl_s_associated_type_map() {
  let text =
    std::fs::read_to_string(corpus().join("probe.imported")).expect("should read the signatures");
  for row in [
    "apply : (u8 -> u8) -> u8",
    "twice : (u8 -> a) -> (a, a)",
    "Point.shown : String",
    "Wrapper.inner : a",
    "Wrapper.inner field",
    "Wrapper.get : &a",
    "Countdown.next : Option<u8>",
    "Countdown implements core::iter::traits::iterator::Iterator",
  ] {
    assert!(
      text.lines().any(|line| line == row),
      "`{row}` should be imported:\n{text}"
    );
  }
}

#[test]
fn a_method_row_is_its_return_type_and_a_trait_method_counts() {
  let text =
    std::fs::read_to_string(corpus().join("probe.imported")).expect("should read the signatures");
  for row in [
    "Point.norm : f64",
    "Point.scaled : probe::Point",
    "Circle.area : f64",
    "Circle.area method",
  ] {
    assert!(
      text.lines().any(|line| line == row),
      "`{row}` should be imported:\n{text}"
    );
  }
}

#[test]
fn every_from_impl_is_listed_and_one_without_a_path_is_a_wildcard() {
  let text =
    std::fs::read_to_string(corpus().join("probe.imported")).expect("should read the signatures");
  assert!(
    text
      .lines()
      .any(|line| line == "ProbeError from probe::Shape"),
    "{text}"
  );
  assert!(
    text.lines().any(|line| line == "ProbeError from *"),
    "`From<std::num::ParseIntError>` has no path here, so it reads as any source:\n{text}"
  );
  assert!(
    !text.contains("Shape from"),
    "an impl listed on its source type is not a conversion into it:\n{text}"
  );
}

#[test]
fn a_method_of_a_dependency_type_is_inferred_from_its_imported_signature() {
  let root = project("methods", true);
  let out = voltaic(&root, &["sig", "methods.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  expect("methods.stdout", &String::from_utf8_lossy(&out.stdout));
  let out = voltaic(&root, &["build", "methods.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  let written =
    std::fs::read_to_string(root.join("methods.vrs")).expect("should write methods.vrs");
  expect("methods.vrs", &written);
}

/// #45: a member of a generic type is read at the receiver's arguments, an
/// impl's own associated type stands for `Self::Item`, and an `impl Fn`
/// argument is an arrow.
#[test]
fn a_generic_member_an_associated_type_and_a_closure_argument_are_inferred() {
  let root = project("generic", true);
  let out = voltaic(&root, &["sig", "generic.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  expect("generic.stdout", &String::from_utf8_lossy(&out.stdout));
}

#[test]
fn the_build_writes_the_types_a_generic_member_gave() {
  let root = project("generic-build", true);
  let out = voltaic(&root, &["build", "generic.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  let written =
    std::fs::read_to_string(root.join("generic.vrs")).expect("should write generic.vrs");
  expect("generic.vrs", &written);
}

#[test]
fn without_the_import_a_generic_member_stays_a_hole() {
  let root = project("generic-without", false);
  let out = voltaic(&root, &["sig", "generic.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  expect(
    "generic_without.stdout",
    &String::from_utf8_lossy(&out.stdout),
  );
}

#[test]
fn without_the_import_a_method_call_stays_a_hole() {
  let root = project("methods-without", false);
  let out = voltaic(&root, &["sig", "methods.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  expect(
    "methods_without.stdout",
    &String::from_utf8_lossy(&out.stdout),
  );
}

#[test]
fn a_question_mark_into_a_dependency_error_with_no_from_is_vlt0711() {
  let root = project("from-join", true);
  let out = voltaic(&root, &["build", "--plain", "from_join.vlt.md"]);
  assert!(!out.status.success(), "`refused` has no `From<Shape>`");
  expect("from_join.stderr", &String::from_utf8_lossy(&out.stderr));
}

#[test]
fn without_the_import_no_from_is_known_missing() {
  let root = project("from-join-without", false);
  let out = voltaic(&root, &["build", "--plain", "from_join.vlt.md"]);
  assert!(
    out.status.success(),
    "with no signatures nothing says the `From` is missing: {}",
    String::from_utf8_lossy(&out.stderr)
  );
}

#[test]
fn another_format_is_refused_with_vlt0902() {
  let out_dir = scratch("format");
  let json = corpus().join("old_format.json");
  let out = voltaic(
    &out_dir,
    &[
      "sig",
      "--import",
      "--plain",
      "--out",
      ".",
      json.to_str().expect("a UTF-8 path"),
    ],
  );
  assert!(!out.status.success(), "another format must be refused");
  let prefix = format!("{}/", corpus().display());
  let said = String::from_utf8_lossy(&out.stderr).replace(&prefix, "");
  expect("old_format.stderr", &said);
}

#[test]
fn a_call_into_a_dependency_is_inferred_from_its_imported_signature() {
  let root = project("with", true);
  let out = voltaic(&root, &["sig", "use.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  expect("use.stdout", &String::from_utf8_lossy(&out.stdout));
}

#[test]
fn without_the_import_a_call_into_a_dependency_stays_a_hole() {
  let root = project("without", false);
  let out = voltaic(&root, &["sig", "use.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  expect("use_without.stdout", &String::from_utf8_lossy(&out.stdout));
}

#[test]
fn the_build_writes_the_types_the_imported_signatures_gave() {
  let root = project("build", true);
  let out = voltaic(&root, &["build", "use.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  let written = std::fs::read_to_string(root.join("use.vrs")).expect("should write use.vrs");
  expect("use.vrs", &written);
}

#[test]
fn a_cached_dependency_is_not_imported_again() {
  let root = project("cached", true);
  let out = voltaic(&root, &["sig", "--import"]);
  assert!(
    out.status.success(),
    "with every dependency cached, the import needs no nightly: {}",
    String::from_utf8_lossy(&out.stderr)
  );
  assert_eq!(
    String::from_utf8_lossy(&out.stdout),
    "1 cached, 0 imported\n"
  );
}

/// #623: a plain import imports the standard library too. Without the pinned
/// nightly's `rust-docs-json` it says so and imports the dependencies as before;
/// `--no-std` asks for neither the import nor the note (doc 112 §14.3).
#[test]
fn a_plain_import_imports_the_standard_library_unless_told_not_to() {
  let root = project("default-std", true);
  let out = voltaic(&root, &["sig", "--import"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  assert!(
    String::from_utf8_lossy(&out.stderr).contains("the standard library is not imported"),
    "without the component the import should say so: {}",
    String::from_utf8_lossy(&out.stderr)
  );
  let skipped = voltaic(&root, &["sig", "--import", "--no-std"]);
  assert!(
    skipped.status.success() && skipped.stderr.is_empty(),
    "{}",
    String::from_utf8_lossy(&skipped.stderr)
  );
  assert_eq!(
    String::from_utf8_lossy(&skipped.stdout),
    "1 cached, 0 imported\n"
  );
}

fn stderr_of(root: &Path, args: &[&str]) -> String {
  let out = voltaic(root, args);
  String::from_utf8_lossy(&out.stderr).into_owned()
}

#[test]
fn the_sidecar_is_emitted_from_the_imported_signatures_and_fmt_agrees() {
  let root = project("wired-emit", true);
  let out = voltaic(&root, &["sig", "--emit", "wired.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  let sidecar =
    std::fs::read_to_string(root.join("wired.vlt.md.sig")).expect("should write wired.vlt.md.sig");
  expect("wired.emitted", &sidecar);
  let out = voltaic(&root, &["fmt", "--check", "wired.vlt.md"]);
  assert!(
    out.status.success(),
    "fmt --check judges the sidecar with the same signatures: {}",
    String::from_utf8_lossy(&out.stderr)
  );
  let out = voltaic(&root, &["sig", "--verify", "wired.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  let out = voltaic(&root, &["sig", "--deny", "io", "wired.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
}

#[test]
fn require_signatures_suggests_the_type_the_imported_signatures_give() {
  let root = project("wired-require", true);
  expect(
    "wired_require.stderr",
    &stderr_of(&root, &["sig", "--require-signatures", "wired.vlt.md"]),
  );
}

#[test]
fn without_the_import_require_signatures_has_no_signature_to_suggest() {
  let root = project("wired-require-without", false);
  expect(
    "wired_require_without.stderr",
    &stderr_of(&root, &["sig", "--require-signatures", "wired.vlt.md"]),
  );
}

#[test]
fn a_missing_dependency_without_the_nightly_names_the_requirement() {
  let root = project("missing", false);
  let out = voltaic(&root, &["sig", "--import"]);
  assert!(
    !out.status.success(),
    "nothing can be imported without the nightly"
  );
  let said = String::from_utf8_lossy(&out.stderr);
  assert!(said.contains("VOLTAIC_RUSTDOC_TOOLCHAIN"), "{said}");
  assert!(said.contains("optional"), "{said}");
}

/// #45: a workspace path dependency has no `source` in the lock file and is
/// imported all the same. `path.lock` names two: `probe`, whose signatures
/// are cached, and `kin`, which is missing until it turns out to be written in
/// Voltaic. Such a crate publishes its own `.vlt.sig`, so it is not imported.
#[test]
fn a_path_dependency_is_imported_unless_it_publishes_its_own_sidecars() {
  let root = project("path", true);
  std::fs::copy(corpus().join("path.lock"), root.join("Cargo.lock")).expect("should copy the lock");
  let out = voltaic(&root, &["sig", "--import"]);
  let said = String::from_utf8_lossy(&out.stderr);
  assert!(
    !out.status.success() && said.contains("1 dependency signature file(s) are missing"),
    "`kin` is a path dependency with nothing cached, so it is wanted: {said}"
  );
  let sidecars = root.join("crates/kin/vlt");
  std::fs::create_dir_all(&sidecars).expect("should make the crate");
  std::fs::write(sidecars.join("lib.vlt.sig"), "").expect("should write a sidecar");
  let out = voltaic(&root, &["sig", "--import"]);
  assert_eq!(
    String::from_utf8_lossy(&out.stdout),
    "1 cached, 0 imported
",
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
}

/// #579: under `@!voltaic::propagate` a call into a Rust dependency gets its
/// `?` when the imported signature says it returns a `Result`.
#[test]
fn a_fallible_call_into_a_dependency_is_propagated_from_its_imported_signature() {
  let root = project("propagate", true);
  let out = voltaic(&root, &["build", "propagate.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  let written =
    std::fs::read_to_string(root.join("propagate.vrs")).expect("should write propagate.vrs");
  expect("propagate.vrs", &written);
}

/// Without the import nothing says the calls can fail, so none gets a `?`.
/// The build says nothing either, which is the half of #579 still open.
#[test]
fn without_the_import_a_call_into_a_dependency_is_not_propagated() {
  let root = project("propagate-without", false);
  let out = voltaic(&root, &["build", "propagate.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  let written =
    std::fs::read_to_string(root.join("propagate.vrs")).expect("should write propagate.vrs");
  expect("propagate_without.vrs", &written);
}

/// 45f: a project with the standard library's signatures in its cache.
/// `std.imported` is the real import (`sig --import --std`) trimmed to the rows
/// `std_use.vlt.md` reaches, under the name the import gives it.
fn std_project(tag: &str, cached: bool) -> PathBuf {
  let root = scratch(tag);
  std::fs::copy(corpus().join("app.lock"), root.join("Cargo.lock")).expect("should copy the lock");
  for source in ["std_use.vlt.md", "std_push.vlt.md", "iterate.vlt.md"] {
    std::fs::copy(corpus().join(source), root.join(source)).expect("should copy the source");
  }
  if cached {
    let sigs = root.join("target/voltaic/sigs");
    std::fs::create_dir_all(&sigs).expect("should make the cache");
    std::fs::copy(
      corpus().join("std.imported"),
      sigs.join("std-1.99.0-nightly-1a98b1e13-61.vlt.sig"),
    )
    .expect("should copy the signatures");
  }
  root
}

#[test]
fn a_standard_library_call_is_inferred_from_its_imported_signature() {
  let root = std_project("std", true);
  let out = voltaic(&root, &["sig", "std_use.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  expect("std_use.stdout", &String::from_utf8_lossy(&out.stdout));
}

/// The emitter half of 45f: a method-marked field applied with `$` is one call.
#[test]
fn a_standard_library_method_applied_with_a_dollar_is_one_call() {
  let root = std_project("std-push", true);
  let out = voltaic(&root, &["build", "std_push.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  let written =
    std::fs::read_to_string(root.join("std_push.vrs")).expect("should write std_push.vrs");
  expect("std_push.vrs", &written);
}

#[test]
fn without_the_standard_library_import_its_calls_stay_holes() {
  let root = std_project("std-without", false);
  let out = voltaic(&root, &["sig", "std_use.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  expect(
    "std_use_without.stdout",
    &String::from_utf8_lossy(&out.stdout),
  );
}

/// #583: `std::future::ready a` is typed `std::future::Ready<a>` once the
/// standard library is imported, and the instance is written over `Future`. The
/// `implements` row is what takes the one to the other, so the build is the
/// same with the import as without it.
#[test]
fn an_instance_over_a_trait_answers_for_an_imported_type_that_implements_it() {
  let source = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/run/future_instance.vlt.md");
  let mut built = Vec::new();
  for (tag, cached) in [("std-trait", true), ("std-trait-without", false)] {
    let root = std_project(tag, cached);
    std::fs::copy(&source, root.join("future_instance.vlt.md")).expect("should copy the source");
    let out = voltaic(&root, &["build", "future_instance.vlt.md"]);
    assert!(
      out.status.success(),
      "{}",
      String::from_utf8_lossy(&out.stderr)
    );
    built.push(
      std::fs::read_to_string(root.join("future_instance.vrs")).expect("should write the build"),
    );
  }
  assert_eq!(
    built[0], built[1],
    "the import changes what is known, not what is built"
  );
}

#[test]
fn two_standard_library_files_are_one_too_many_and_neither_is_read() {
  let root = std_project("std-twice", true);
  std::fs::copy(
    corpus().join("std.imported"),
    root.join("target/voltaic/sigs/std-1.98.0-61.vlt.sig"),
  )
  .expect("should copy a second file");
  let out = voltaic(&root, &["sig", "std_use.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  expect(
    "std_use_without.stdout",
    &String::from_utf8_lossy(&out.stdout),
  );
}

#[test]
fn importing_the_standard_library_without_its_json_names_the_component() {
  let root = std_project("std-missing", false);
  let out = voltaic(&root, &["sig", "--import", "--std"]);
  assert!(!out.status.success());
  let said = String::from_utf8_lossy(&out.stderr);
  assert!(said.contains("rust-docs-json"), "{said}");
  assert!(said.contains("optional"), "{said}");
}

/// The real import, run only where the pinned nightly's `rust-docs-json`
/// component is installed: CI has none, so it skips there, as the nightly
/// import of a dependency does.
#[test]
fn the_standard_library_imports_from_the_rust_docs_json_component() {
  let Some(toolchain) = std::env::var_os("VOLTAIC_RUSTDOC_TOOLCHAIN") else {
    eprintln!("skipping: VOLTAIC_RUSTDOC_TOOLCHAIN is unset");
    return;
  };
  let json = PathBuf::from(toolchain).join("share/doc/rust/json");
  if !json.join("std.json").is_file() {
    eprintln!(
      "skipping: no rust-docs-json component under {}",
      json.display()
    );
    return;
  }
  let root = std_project("std-import", false);
  let out = voltaic(
    &root,
    &["sig", "--import", "--std", &json.display().to_string()],
  );
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  let written = String::from_utf8_lossy(&out.stdout).trim().to_string();
  let text = std::fs::read_to_string(&written).expect("the import names the file it wrote");
  for row in [
    "String.len : usize",
    "str.len : usize",
    "Vec.push : ()",
    "String::new : () -> String",
    "std::future::Ready implements std::future::Future",
  ] {
    assert!(text.lines().any(|l| l == row), "{row} should be imported");
  }
}

#[test]
fn the_cache_follows_cargo_target_dir() {
  let root = project("target_dir", true);
  std::fs::rename(root.join("target"), root.join("elsewhere")).expect("should move the cache");
  let out = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(["sig", "--import"])
    .current_dir(&root)
    .env("CARGO_TARGET_DIR", "elsewhere")
    .env_remove("VOLTAIC_RUSTDOC_TOOLCHAIN")
    .output()
    .expect("should run the voltaic binary");
  assert_eq!(
    String::from_utf8_lossy(&out.stdout),
    "1 cached, 0 imported\n",
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  let without = voltaic(&root, &["sig", "--import"]);
  assert!(
    !without.status.success(),
    "the default target/ is empty now"
  );
}

/// #623: a trait's provided method is a row of every implementor that does not
/// override it, with `Self` and the impl's associated types substituted. An
/// override is the impl's own row, and a provided method whose result names a
/// variable of its own has a member scheme: its whole type, receiver first, with
/// the impl's variables lettered before the method's own (doc 112 §14).
#[test]
fn a_provided_trait_method_is_a_row_of_each_implementor() {
  let text =
    std::fs::read_to_string(corpus().join("probe.imported")).expect("should read the signatures");
  for row in [
    "Countdown.pair : (u8, u8)",
    "Countdown.pair method",
    "Countdown.same : probe::Countdown",
    "Wrapper.pair : (a, a)",
    "Wrapper.same : probe::Wrapper<a>",
    "Countdown.tagged : probe::Countdown -> a -> (a, u8)",
    "Wrapper.tagged : probe::Wrapper<a> -> b -> (b, a)",
  ] {
    assert!(
      text.lines().any(|line| line == row),
      "`{row}` should be imported:\n{text}"
    );
  }
}

/// #623: `.filter` and `.map` are typed from their member schemes, `Filter.next`
/// through the projection of `Chars`' `Item`, and `Vec.iter` and `String.chars`
/// through `Deref` to `[T]` and `str`.
#[test]
fn an_iterator_chain_is_inferred_from_member_schemes_and_deref() {
  let root = std_project("std-iterate", true);
  let out = voltaic(&root, &["sig", "iterate.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  expect("iterate.stdout", &String::from_utf8_lossy(&out.stdout));
}

#[test]
fn without_the_standard_library_import_an_iterator_chain_stays_holes() {
  let root = std_project("std-iterate-without", false);
  let out = voltaic(&root, &["sig", "iterate.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  expect(
    "iterate_without.stdout",
    &String::from_utf8_lossy(&out.stdout),
  );
}

/// #623: a call to a provided method is inferred from the row the import gave
/// the implementor, and the build writes that type.
#[test]
fn a_provided_trait_method_is_inferred_from_its_imported_row() {
  let root = project("provided", true);
  let out = voltaic(&root, &["sig", "provided.vlt.md"]);
  expect("provided.stdout", &String::from_utf8_lossy(&out.stdout));
}

/// #514: an argument written bare is borrowed from a dependency's parameter type, which
/// only its imported signatures give: `total(&bytes, …)` and `parse(&text)`.
#[test]
fn a_bare_argument_is_borrowed_from_a_dependency_s_parameter_type() {
  let root = project("borrow", true);
  let out = voltaic(&root, &["build", "borrow_inferred.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  let written = std::fs::read_to_string(root.join("borrow_inferred.vrs"))
    .expect("should write borrow_inferred.vrs");
  expect("borrow_inferred.vrs", &written);
}

/// Without the import nothing says the parameters are references, so the arguments
/// are passed as written and rustc's error names them.
#[test]
fn without_the_import_a_bare_argument_is_passed_as_written() {
  let root = project("borrow-without", false);
  let out = voltaic(&root, &["build", "borrow_inferred.vlt.md"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  let written = std::fs::read_to_string(root.join("borrow_inferred.vrs"))
    .expect("should write borrow_inferred.vrs");
  expect("borrow_inferred_without.vrs", &written);
}
