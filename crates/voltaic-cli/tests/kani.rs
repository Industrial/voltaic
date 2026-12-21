//! `voltaic build --kani`: refinements exported as Kani contracts.
//!
//! Industrial/voltaic#58, doc 123 (`docs/123 - 125 - Verifier Export.md`). The
//! flag is an output mode, not a surface construct. For every `pub` function
//! with a refinement it writes `#[cfg_attr(kani, kani::requires(..))]` from the
//! refined parameters, `#[cfg_attr(kani, kani::ensures(..))]` from a
//! `where result`, and one `#[kani::proof_for_contract]` harness per function
//! in a `#[cfg(kani)] mod __vlt_kani`. Everything it adds is behind a `kani`
//! cfg that only the verifier sets, so an ordinary build of the output names
//! nothing outside `core`, `alloc` and `std`.
//!
//! A parameter that is not a scalar gets its own harness argument: a plain
//! `data` derives `kani::Arbitrary` under the cfg, a slice is a
//! non-deterministic slice of an arbitrary array, a `Vec` is `any_vec`, both
//! of at most `--kani-bound` elements (4 by default), and a `&mut` parameter
//! is named in `kani::modifies`.
//!
//! Five things are pinned here:
//!
//! 1. a program with no `pub` refined function is byte-identical with and
//!    without the flag, so the mode costs nothing where it has nothing to say;
//! 2. a program with one matches its golden, `tests/kani/<stem>.vrs`, exactly;
//! 3. that output still compiles under plain rustc and prints what the
//!    program's `.stdout` says, because the cfg hides every addition;
//! 4. what the export refuses, `VLT0811` and `VLT0812`, is a case under
//!    `tests/kani/` with its `.stderr`.
//!
//! 5. a deliberately false refinement, `tests/kani/refuted/`, is refused by
//!    the solver, and with the solver off is exported as its golden, which
//!    Kani must then refute.
//!
//! Kani itself is not run here: its contracts need `-Z function-contracts`,
//! which is unstable, so `.github/workflows/kani-nightly.yml` runs it over
//! `tests/refine/` and `tests/kani/refuted/` on a schedule and gates
//! nothing. Doc 123 §8 records a measured run of exactly these goldens.
//!
//! The stage needs Z3, like `refine.rs`.

mod support;

use std::path::{Path, PathBuf};
use std::process::Command;

fn listed(dir: &Path) -> Vec<PathBuf> {
  let mut found: Vec<PathBuf> = std::fs::read_dir(dir)
    .unwrap_or_else(|e| panic!("should read {}: {e}", dir.display()))
    .map(|e| e.expect("should read an entry").path())
    .filter(|p| p.extension().is_some_and(|x| x == "vlt"))
    .collect();
  found.sort();
  found
}

fn refine_corpus() -> Vec<PathBuf> {
  listed(&Path::new(env!("CARGO_MANIFEST_DIR")).join("../../tests/refine"))
}

fn kani_dir() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/kani")
}

fn exports(rust: &str) -> bool {
  rust.contains("mod __vlt_kani")
}

#[test]
fn every_refined_program_builds_under_the_flag_and_exports_only_what_is_public() {
  let updating = std::env::var_os("VOLTAIC_UPDATE").is_some();
  let mut exported = 0;
  for source in refine_corpus() {
    let stem = source.file_stem().expect("a stem").to_str().expect("UTF-8");
    let plain = support::transpile_path(&source);
    let kani = support::transpile_path_kani(&source);
    let golden = kani_dir().join(format!("{stem}.vrs"));
    if !exports(&kani.rust) {
      assert_eq!(
        kani.rust,
        plain.rust,
        "{}: `--kani` changed a program with no `pub` refined function",
        source.display()
      );
      assert!(
        !golden.exists(),
        "{} has a golden, but the program exports nothing",
        golden.display()
      );
      continue;
    }
    exported += 1;
    if updating {
      std::fs::write(&golden, &kani.rust).expect("should write the golden");
      continue;
    }
    let expected = std::fs::read_to_string(&golden).unwrap_or_else(|e| {
      panic!(
        "{} exports a contract and needs {} ({e}); record it with VOLTAIC_UPDATE=1",
        source.display(),
        golden.display()
      )
    });
    assert_eq!(
      kani.rust,
      expected,
      "{}: the export changed",
      source.display()
    );
    let printed = kani.run();
    let stdout = std::fs::read_to_string(source.with_extension("stdout")).expect("a .stdout");
    assert_eq!(
      printed,
      stdout,
      "{}: the exported program printed something else",
      source.display()
    );
    for added in kani.rust.lines().filter(|l| l.contains("kani")) {
      let line = added.trim();
      assert!(
        line.starts_with("//")
          || line.starts_with("#[cfg_attr(kani,")
          || line == "#[cfg(kani)]"
          || line == "mod __vlt_kani {"
          || line.starts_with("#[kani::proof_for_contract(")
          || line.starts_with("#[kani::unwind(")
          || line.contains("kani::any")
          || line.contains("kani::vec::any_vec::<"),
        "{}: `{line}` names Kani outside its cfg",
        source.display()
      );
    }
  }
  assert!(
    exported > 0,
    "tests/refine/ should hold a program with a `pub` refined function"
  );
  assert!(
    !updating,
    "goldens rewritten; review the diff and re-run without VOLTAIC_UPDATE"
  );
}

#[test]
fn the_bound_is_the_length_the_harness_names() {
  let source = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../tests/refine/exported_shapes.vlt");
  let out = std::env::temp_dir().join(format!("voltaic-kani-bound-{}.vrs", std::process::id()));
  let built = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("build")
    .arg(&source)
    .args(["--plain", "--kani-bound", "9", "-o"])
    .arg(&out)
    .output()
    .expect("should run the voltaic binary");
  assert!(
    built.status.success(),
    "{}",
    String::from_utf8_lossy(&built.stderr)
  );
  let rust = std::fs::read_to_string(&out).expect("should read the output");
  std::fs::remove_file(&out).ok();
  std::fs::remove_file(out.with_extension("map")).ok();
  let default = support::transpile_path_kani(&source).rust.clone();
  assert_eq!(
    rust,
    default
      .replace("[_; 4]", "[_; 9]")
      .replace("any_vec::<_, 4>", "any_vec::<_, 9>")
      .replace("kani::unwind(5)", "kani::unwind(10)"),
    "`--kani-bound 9` should change the bound and nothing else"
  );
  assert_ne!(rust, default, "the fixture should hold a bounded parameter");
}

/// AC 2 of #58: a refinement that is false. The solver refuses it, so the
/// only way to Kani is `--no-refine`, and what is exported then is pinned so
/// the nightly job refutes exactly this text.
#[test]
fn a_false_refinement_is_refused_by_the_solver_and_exported_only_unproved() {
  let updating = std::env::var_os("VOLTAIC_UPDATE").is_some();
  let cases = listed(&kani_dir().join("refuted"));
  assert!(
    !cases.is_empty(),
    "tests/kani/refuted/ should hold a false refinement"
  );
  for source in &cases {
    let proved = Command::new(env!("CARGO_BIN_EXE_voltaic"))
      .arg("build")
      .arg(source)
      .args(["--plain", "--kani", "-o"])
      .arg(std::env::temp_dir().join(format!("voltaic-kani-refuted-{}.vrs", std::process::id())))
      .output()
      .expect("should run the voltaic binary");
    assert!(
      !proved.status.success(),
      "{} holds a false refinement, and the solver accepted it",
      source.display()
    );
    let stderr = String::from_utf8_lossy(&proved.stderr);
    assert!(stderr.contains("error[VLT0803]"), "{stderr}");
    let unproved = support::transpile_path_kani_unproved(source);
    assert!(
      exports(&unproved.rust),
      "{} should export its contract",
      source.display()
    );
    let golden = source.with_extension("vrs");
    if updating {
      std::fs::write(&golden, &unproved.rust).expect("should write the golden");
      continue;
    }
    let expected = std::fs::read_to_string(&golden)
      .unwrap_or_else(|e| panic!("{} needs a golden ({e})", source.display()));
    assert_eq!(
      unproved.rust,
      expected,
      "{}: the export changed",
      source.display()
    );
  }
  assert!(
    !updating,
    "goldens rewritten; review the diff and re-run without VOLTAIC_UPDATE"
  );
}

fn stderr_of(source: &Path) -> String {
  let out = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("build")
    .arg(source)
    .args(["--plain", "--kani", "-o"])
    .arg(std::env::temp_dir().join(format!("voltaic-kani-discard-{}.vrs", std::process::id())))
    .output()
    .expect("should run the voltaic binary");
  assert!(
    !out.status.success(),
    "{} should be refused under --kani",
    source.display()
  );
  let text = String::from_utf8_lossy(&out.stderr).to_string();
  let name = source.file_name().expect("a name").to_string_lossy();
  text.replace(&source.display().to_string(), &name)
}

#[test]
fn every_refusal_prints_its_expectation() {
  let updating = std::env::var_os("VOLTAIC_UPDATE").is_some();
  let cases = listed(&kani_dir());
  assert!(
    cases.len() >= 2,
    "tests/kani/ should hold a case for VLT0811 and VLT0812"
  );
  for source in &cases {
    let actual = stderr_of(source);
    let expected_path = source.with_extension("stderr");
    if updating {
      std::fs::write(&expected_path, &actual).expect("should write the expectation");
      continue;
    }
    let expected = std::fs::read_to_string(&expected_path)
      .unwrap_or_else(|e| panic!("{} has no expectation ({e})", source.display()));
    assert_eq!(
      actual,
      expected,
      "{} printed something else",
      source.display()
    );
    let plain = std::process::Command::new(env!("CARGO_BIN_EXE_voltaic"))
      .arg("build")
      .arg(source)
      .args(["--plain", "-o"])
      .arg(std::env::temp_dir().join(format!("voltaic-kani-plain-{}.vrs", std::process::id())))
      .output()
      .expect("should run the voltaic binary");
    assert!(
      plain.status.success(),
      "{} should build without the flag: what `--kani` refuses is the export, not the program",
      source.display()
    );
  }
  assert!(
    !updating,
    "expectations rewritten; review the diff and re-run without VOLTAIC_UPDATE"
  );
}
