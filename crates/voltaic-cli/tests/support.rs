//! Shared helpers for the end-to-end tests.
//!
//! A `mod support;` include rather than a construct file, because an
//! integration test's helpers are not part of the crate's vocabulary — doc 06
//! §7 exempts `tests/` from the one-construct rule for exactly this reason.

#![allow(dead_code)]

use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::LazyLock;

/// The toolchain's rustc, from `voltaic_driver::rustc_path`.
///
/// This was `env!("VOLTAIC_RUSTC")` against `voltaic-cli`'s own `build.rs` until
/// plan 50 leaf 1 moved that script to `voltaic-driver` — `cargo::rustc-env`
/// bakes into the crate carrying the script, so the value is no longer
/// readable from here and the driver's resolution is now the only one.
///
/// Resolving from `PATH` directly is still unreliable, which is why the
/// resolution is the driver's and not a `PATH` lookup: under `blaze test` the
/// test process sees NixOS's `stub-ld` shim instead. `rustc_path` falls
/// through it because it **verifies** each candidate.
static RUSTC: LazyLock<String> = LazyLock::new(|| {
  voltaic_driver::rustc_path()
    .map(|path| path.display().to_string())
    // Name it anyway when nothing resolves, so `skip_without_rustc`'s message
    // says something rather than nothing.
    .unwrap_or_else(|| "rustc".to_string())
});

/// Every crate whose `src/` is generated from Voltaic, with the plan that ported
/// it, read from `seed/GENERATION`.
///
/// **A file rather than a constant, because the list was in four places and
/// three had drifted.** `conformance.rs` said *"Two crates"* with three
/// ported; `bootstrap.rs` and `bootstrap.sh` both named two, so a clean clone
/// did not rebuild the third and the test that would have caught it read the
/// same stale list. `seed/GENERATION` is now the only copy, and `bootstrap.sh`
/// reads the same file.
///
/// The order is the order they were ported, which is also dependency order:
/// `voltaic-fmt` reads `voltaic-ast`'s types, so a staged check of the second
/// needs the first already in place.
pub fn ported() -> Vec<(String, u32)> {
  generations()
    .into_iter()
    .map(|(name, plan, _)| (name, plan))
    .collect()
}

/// The same list with row 102's third column: the generation each crate's
/// `.vlt` is written in, `g4` since #504 retired the g2 blob.
///
/// `bootstrap.sh` reads the same file and chooses the blob per crate, which is
/// what made row 103 and the 4.0 turn migrations rather than one commit each:
/// crates crossed one at a time, with a reviewable state after each.
pub fn generations() -> Vec<(String, u32, String)> {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../seed/GENERATION");
  let text = std::fs::read_to_string(&path)
    .unwrap_or_else(|e| panic!("should read {}: {e}", path.display()));
  let out: Vec<(String, u32, String)> = text
    .lines()
    .map(str::trim)
    .filter(|l| !l.is_empty() && !l.starts_with('#'))
    .map(|l| {
      let mut parts = l.split_whitespace();
      let name = parts
        .next()
        .unwrap_or_else(|| panic!("seed/GENERATION: `{l}` is not `crate plan generation`"));
      let plan: u32 = parts
        .next()
        .unwrap_or_else(|| panic!("seed/GENERATION: `{l}` has no plan number"))
        .parse()
        .unwrap_or_else(|e| panic!("seed/GENERATION: `{l}` has no plan number: {e}"));
      let generation = parts
        .next()
        .unwrap_or_else(|| {
          panic!(
            "seed/GENERATION: `{l}` has no generation column. Row 102 added it; a line              without one would silently pick a blob."
          )
        })
        .to_string();
      assert!(
        generation == "g4",
        "seed/GENERATION: `{l}` marks the generation `{generation}`; expected g4 — \
         `g1` and `g2` were retired with their blobs (row 102 §3.1, doc 142 §7) and \
         no `g3` blob ever existed (doc 142 Q1), so a line naming any of them would \
         send `bootstrap.sh` at a file that is not there"
      );
      assert!(
        parts.next().is_none(),
        "seed/GENERATION: `{l}` has a fourth column, which nothing reads"
      );
      (name.to_string(), plan, generation)
    })
    .collect();
  assert!(
    !out.is_empty(),
    "seed/GENERATION should name at least one crate"
  );
  out
}

/// Whether `path` is a Voltaic source: a `.vlt`, or a literate `.vlt.md`
/// (Industrial/voltaic#158), whose `voltaic` blocks are the program.
pub fn is_source(path: &Path) -> bool {
  path.extension().is_some_and(|x| x == "vlt") || is_literate(path)
}

/// Whether `path` is a literate source. `Path::extension` of `a.vlt.md` is
/// `md`, so this is a suffix test on the name.
pub fn is_literate(path: &Path) -> bool {
  path
    .file_name()
    .is_some_and(|n| n.to_string_lossy().ends_with(".vlt.md"))
}

/// `path` with its source suffix, `.vlt` or `.vlt.md`, replaced by `ext`: a
/// literate `tour.vlt.md` keeps its expectation in `tour.stdout`, not
/// `tour.vlt.stdout`, the same name `voltaic build` gives its `.vrs`.
pub fn beside(path: &Path, ext: &str) -> PathBuf {
  let name = path.file_name().expect("a name").to_string_lossy();
  match name.strip_suffix(".vlt.md") {
    Some(stem) => path.with_file_name(format!("{stem}.{ext}")),
    None => path.with_extension(ext),
  }
}

/// A source's stem: `tour` for `tour.vlt` and for `tour.vlt.md`, where
/// `Path::file_stem` answers `tour.vlt`.
pub fn stem(path: &Path) -> String {
  let name = path.file_name().expect("a name").to_string_lossy();
  match name.strip_suffix(".vlt.md") {
    Some(stem) => stem.to_string(),
    None => path
      .file_stem()
      .expect("a stem")
      .to_string_lossy()
      .to_string(),
  }
}

/// Every Voltaic source directly in `dir`, plain and literate, sorted.
pub fn sources_in(dir: &Path) -> Vec<PathBuf> {
  let mut found: Vec<PathBuf> = std::fs::read_dir(dir)
    .unwrap_or_else(|e| panic!("should read {}: {e}", dir.display()))
    .map(|entry| entry.expect("should read an entry").path())
    .filter(|path| is_source(path))
    .collect();
  found.sort();
  found
}

/// Every Voltaic source under `dir`, at any depth, sorted. Hidden directories
/// and `target` are not entered.
pub fn sources_under(dir: &Path) -> Vec<PathBuf> {
  fn walk(dir: &Path, out: &mut Vec<PathBuf>) {
    let Ok(entries) = std::fs::read_dir(dir) else {
      return;
    };
    for entry in entries.flatten() {
      let path = entry.path();
      let name = entry.file_name().to_string_lossy().to_string();
      if path.is_dir() {
        if name != "target" && !name.starts_with('.') {
          walk(&path, out);
        }
      } else if is_source(&path) {
        out.push(path);
      }
    }
  }
  let mut found = Vec::new();
  walk(dir, &mut found);
  found.sort();
  found
}

/// A source's text as the compiler reads it: a `.vlt` as written, a literate
/// page translated line for line, so a line number means the same in both.
pub fn source_text(path: &Path) -> String {
  let raw =
    std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()));
  voltaic_driver::voltaic_text(path, raw)
}

/// A `.vlt` to hand a tool that reads only Voltaic, such as `tree-sitter parse`
/// or an editor: the file itself, or for a literate page its translation,
/// written to a scratch directory under the page's own stem (doc 137 §3.3).
pub fn plain(path: &Path) -> PathBuf {
  if !is_literate(path) {
    return path.to_path_buf();
  }
  let parent: String = path
    .parent()
    .map(|p| p.display().to_string())
    .unwrap_or_default()
    .chars()
    .map(|c| if c.is_ascii_alphanumeric() { c } else { '_' })
    .collect();
  let dir = std::env::temp_dir()
    .join(format!("voltaic-plain-{}", std::process::id()))
    .join(parent);
  std::fs::create_dir_all(&dir).expect("should create the scratch directory");
  let copy = dir.join(beside(Path::new(path.file_name().expect("a name")), "vlt"));
  std::fs::write(&copy, source_text(path)).expect("should write the translation");
  copy
}

/// Whether a `.vlt` or a `.vlt.md` sits at `path` with its extension replaced:
/// the reverse of [`beside`], for the checks that an expectation has a source.
pub fn has_source(expectation: &Path) -> bool {
  expectation.with_extension("vlt").exists() || expectation.with_extension("vlt.md").exists()
}

pub struct Case {
  pub rust: String,
  vrs: PathBuf,
  dir: PathBuf,
}

impl Case {
  /// The source map `voltaic build` wrote beside the `.vrs` (plan 06).
  pub fn map_path(&self) -> PathBuf {
    let mut name = self.vrs.file_name().expect("a name").to_os_string();
    name.push(".map");
    self.vrs.with_file_name(name)
  }

  /// Compile the generated Rust with real rustc and run it, returning stdout.
  ///
  /// Asserts **zero stderr**, not merely a zero exit code: a warning is a
  /// defect in the emitter, because the user never wrote the generated line it
  /// would point at.
  pub fn run(&self) -> String {
    let bin = self.dir.join("program");
    let out = Command::new(rustc())
      .args(["--edition", "2024", "-o"])
      .arg(&bin)
      .arg(&self.vrs)
      .output()
      .expect("should run rustc");
    assert!(
      out.stderr.is_empty(),
      "rustc should emit nothing for generated code, got:\n{}",
      String::from_utf8_lossy(&out.stderr)
    );
    assert!(
      out.status.success(),
      "rustc should compile the generated .vrs"
    );

    let run = Command::new(&bin).output().expect("should run the binary");
    assert!(run.status.success(), "the compiled binary should exit 0");
    String::from_utf8_lossy(&run.stdout).into_owned()
  }

  /// Compile the generated Rust **as a test binary** and run its tests.
  ///
  /// Doc 03 §15's test module is `#[cfg(test)]`, so an ordinary build does
  /// not compile it at all — which means the corpus checked *nothing* about
  /// the generated tests until this existed: not that they compile, not that
  /// they pass, not that two slugs collided into one function name.
  ///
  /// A no-op for a file with no test module, so every case can call it.
  pub fn run_tests(&self) {
    let rust = std::fs::read_to_string(&self.vrs).expect("should read the .vrs");
    if !rust.contains("#[cfg(test)]") {
      return;
    }

    let bin = self.dir.join("tests");
    let out = Command::new(rustc())
      .args(["--edition", "2024", "--test", "-o"])
      .arg(&bin)
      .arg(&self.vrs)
      .output()
      .expect("should run rustc");
    assert!(
      out.stderr.is_empty(),
      "rustc should emit nothing for the generated test module, got:\n{}",
      String::from_utf8_lossy(&out.stderr)
    );
    assert!(
      out.status.success(),
      "rustc should compile the generated test module"
    );

    let run = Command::new(&bin).output().expect("should run the tests");
    assert!(
      run.status.success(),
      "the generated tests should pass:\n{}",
      String::from_utf8_lossy(&run.stdout)
    );
  }
}

impl Drop for Case {
  fn drop(&mut self) {
    std::fs::remove_dir_all(&self.dir).ok();
  }
}

fn workspace_root() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..")
}

/// A rustfmt that behaves like rustfmt.
///
/// Verified rather than trusted, the same rule `build.rs` applies to rustc —
/// plan 03's third blaze shim is why that rule exists.
fn rustfmt_path() -> Option<PathBuf> {
  let dir = Path::new(rustc()).parent()?;
  let candidate = dir.join("rustfmt");
  let works = Command::new(&candidate)
    .arg("--version")
    .output()
    .is_ok_and(|o| o.status.success() && String::from_utf8_lossy(&o.stdout).contains("rustfmt"));
  works.then_some(candidate)
}

pub fn rustfmt_available() -> bool {
  rustfmt_path().is_some()
}

/// Format `rust` with rustfmt's **defaults**, outside the repository.
///
/// This repo's own `rustfmt.toml` sets two-space indentation, which governs
/// Voltaic's *source*. Voltaic's *output* uses rustfmt's default four, so running
/// rustfmt inside the repo would grade the output against the wrong config —
/// a real finding from plan 04's probe, where every example "failed" purely on
/// indentation until the check moved out of the tree.
pub fn rustfmt(rust: &str) -> String {
  let fmt = rustfmt_path().expect("caller should check rustfmt_available");
  // `std::env::temp_dir()` is outside the repository, so no `rustfmt.toml`
  // applies and rustfmt uses its defaults.
  let dir = scratch("rustfmt");
  let file = dir.join("generated.rs");
  std::fs::write(&file, rust).expect("should write the generated Rust");

  let out = Command::new(&fmt)
    .args(["--edition", "2024"])
    .arg(&file)
    .output()
    .expect("should run rustfmt");
  assert!(
    out.status.success(),
    "rustfmt failed on generated code:\n{}",
    String::from_utf8_lossy(&out.stderr)
  );
  let formatted = std::fs::read_to_string(&file).expect("should read the formatted file");
  std::fs::remove_dir_all(&dir).ok();
  formatted
}

/// Format `rust` with **this repository's** config, for a file that will live
/// in the tree.
///
/// The opposite question from [`rustfmt`] above, and deliberately a second
/// function rather than a flag on the first. That one grades the **emitter**,
/// so it formats outside the tree where rustfmt's defaults apply; this one
/// produces a file that will be **committed into `src/`** and graded by
/// `cargo fmt --check` like every other file there, so the repository's
/// `rustfmt.toml` is the right config and not the wrong one.
///
/// Plan 68 leaf 0. Voltaic's output is four-space and this repo is two-space, so
/// without this step every generated file in `crates/voltaic-ast/src/` would
/// fail the lint gate on indentation alone.
pub fn rustfmt_in_place(rust: &str) -> String {
  let fmt = rustfmt_path().expect("caller should check rustfmt_available");
  let dir = workspace_root().join("target/voltaic-port-fmt");
  std::fs::create_dir_all(&dir).expect("should create the scratch directory");
  let file = dir.join("generated.rs");
  std::fs::write(&file, rust).expect("should write the generated Rust");

  let config = workspace_root().join("rustfmt.toml");
  let out = Command::new(&fmt)
    .arg("--config-path")
    .arg(&config)
    // **`skip_children`, or a `mod x;` sends rustfmt looking for the file.**
    // The port writes one module per file and nine of them declare
    // submodules, so without this rustfmt reports *"failed to resolve mod
    // `binding`"* against a scratch directory holding only the one file.
    // Formatting one file is the whole job here.
    //
    // A `--config` override rather than the `--skip-children` flag, which
    // this rustfmt does not have: it is a config key, and `--config` sets one
    // without disturbing the `rustfmt.toml` the repository commits.
    .args(["--config", "skip_children=true"])
    .arg(&file)
    .output()
    .expect("should run rustfmt");
  assert!(
    out.status.success(),
    "rustfmt failed on the port's output:\n{}",
    String::from_utf8_lossy(&out.stderr)
  );
  std::fs::read_to_string(&file).expect("should read the formatted file")
}

/// A scratch directory unique to this call.
///
/// Keyed by a counter as well as the pid: keying on the tag alone let two
/// concurrent tests share a directory, so one test's `Case::drop` deleted the
/// `.vrs` another was still compiling. Found by running the suite, not by
/// reading it.
fn scratch(tag: &str) -> PathBuf {
  use std::sync::atomic::{AtomicUsize, Ordering};
  static NEXT: AtomicUsize = AtomicUsize::new(0);
  let n = NEXT.fetch_add(1, Ordering::Relaxed);
  let dir = std::env::temp_dir().join(format!("voltaic-{tag}-{}-{n}", std::process::id()));
  std::fs::create_dir_all(&dir).expect("should create a scratch directory");
  dir
}

/// Transpile an `examples/` fixture, named `x.vlt` whether it is that or the
/// literate `x.vlt.md`.
pub fn transpile(example: &str) -> Case {
  let plain = workspace_root().join("examples").join(example);
  let source = if plain.is_file() {
    plain
  } else {
    workspace_root()
      .join("examples")
      .join(format!("{example}.md"))
  };
  transpile_path(&source)
}

/// Transpile the `.vlt` at `source`, wherever it lives.
///
/// Plan 08 (`docs/13 - 08 - Run Expectations.md`) leaf 1: the run corpus is
/// under `tests/run/`, not `examples/`, so it needs a path rather than a name.
pub fn transpile_path(source: &Path) -> Case {
  let stem = beside(source, "vrs");
  let tag = stem
    .file_stem()
    .expect("a stem")
    .to_str()
    .expect("a UTF-8 stem");
  build(source, tag)
}

/// Transpile a 3.x page that the compiler's entry point refuses, through the
/// migrator's own reading, `voltaic_driver::transpile`, which accepts every
/// retired spelling (doc 142 §9 OQ5). A migrate fixture is 3.x on both sides
/// when it exercises one rewrite, and this is how the test still runs both.
#[allow(dead_code)]
pub fn transpile_retired(source: &Path, tag: &str) -> Case {
  let raw = std::fs::read_to_string(source)
    .unwrap_or_else(|e| panic!("should read {}: {e}", source.display()));
  let text = voltaic_driver::voltaic_text(source, raw);
  let rust = voltaic_driver::transpile(source, &text)
    .unwrap_or_else(|problems| panic!("{} should transpile: {problems:?}", source.display()));
  let dir = scratch(tag);
  let vrs = dir.join(format!("{tag}.vrs"));
  std::fs::write(&vrs, &rust).expect("should write the generated Rust");
  Case { rust, vrs, dir }
}

/// The same, under `--verifiable`: the lowering Industrial/voltaic#66 adds for
/// an outside verifier. The scratch tag is suffixed so a case built both ways
/// in one test run does not share a directory.
pub fn transpile_path_verifiable(source: &Path) -> Case {
  let named = beside(source, "vrs");
  let stem = named
    .file_stem()
    .expect("a stem")
    .to_str()
    .expect("a UTF-8 stem");
  build_with(source, &format!("{stem}_verifiable"), &["--verifiable"])
}

/// The same, under `--kani`: the opt-in Kani contract export of
/// Industrial/voltaic#58. Suffixed like the verifiable build.
#[allow(dead_code)]
pub fn transpile_path_kani(source: &Path) -> Case {
  let named = beside(source, "vrs");
  let stem = named
    .file_stem()
    .expect("a stem")
    .to_str()
    .expect("a UTF-8 stem");
  build_with(source, &format!("{stem}_kani"), &["--kani"])
}

/// The same with the solver off, `--no-refine --kani`: the export of a
/// refinement nothing proved, which is how a false one reaches Kani
/// (`tests/kani/refuted/`, Industrial/voltaic#58).
#[allow(dead_code)]
pub fn transpile_path_kani_unproved(source: &Path) -> Case {
  let named = beside(source, "vrs");
  let stem = named
    .file_stem()
    .expect("a stem")
    .to_str()
    .expect("a UTF-8 stem");
  build_with(
    source,
    &format!("{stem}_kani_unproved"),
    &["--no-refine", "--kani"],
  )
}

/// The verified rustc path, for handing to a child process.
pub fn rustc() -> &'static str {
  RUSTC.as_str()
}

/// Whether a rustc that actually runs is available.
///
/// Verified by execution, not by the path existing — plan 01 found NixOS's
/// `stub-ld` shim answering to `rustc` under `blaze test`, which fails only
/// when invoked.
pub fn rustc_runs() -> bool {
  Command::new(rustc())
    .arg("--version")
    .output()
    .is_ok_and(|o| o.status.success())
}

/// Skip `test` — reporting that it was skipped — when no rustc will run.
///
/// Returns `true` if the caller should return early. A silent skip is worse
/// than no test, so the reason is printed.
pub fn skip_without_rustc(test: &str) -> bool {
  if rustc_runs() {
    return false;
  }
  eprintln!("skipping {test}: no working rustc at {}", rustc());
  true
}

/// A cargo that actually runs, for the tests that build a nested project.
///
/// **Not** `env!("CARGO")` alone. Under `blaze test` that is
/// `~/.blaze/toolchains/…/bin/cargo`, a generic-linux binary NixOS refuses to
/// execute:
///
/// ```text
/// Could not start dynamically linked executable: …/bin/cargo
/// ```
///
/// which is the fourth time a toolchain binary has answered to the right name
/// and not worked (plan 01's `stub-ld` rustc, plan 03's two blaze shims, now
/// this). So the rule AGENTS.md records is applied again: try the candidates
/// in order and **check the banner**, never trust the name.
pub fn cargo_path() -> Option<PathBuf> {
  let from_env = std::env::var_os("CARGO").map(PathBuf::from);
  let baked = PathBuf::from(env!("CARGO"));
  let from_path = std::env::var_os("PATH").into_iter().flat_map(|paths| {
    std::env::split_paths(&paths)
      .map(|d| d.join("cargo"))
      .collect::<Vec<_>>()
  });

  from_env
    .into_iter()
    .chain(std::iter::once(baked))
    .chain(from_path)
    .find(|c| {
      Command::new(c).arg("--version").output().is_ok_and(|o| {
        o.status.success() && String::from_utf8_lossy(&o.stdout).starts_with("cargo ")
      })
    })
}

/// Skip `test` when no cargo will run.
pub fn skip_without_cargo(test: &str) -> bool {
  if cargo_path().is_some() {
    return false;
  }
  eprintln!("skipping {test}: no working cargo (blaze's is not executable on NixOS)");
  true
}

/// Transpile inline source. Used only where a fixture would exist solely to
/// pin one grammar rule; anything a reader should be able to run lives in
/// `examples/` as a file (doc 06 §7).
pub fn transpile_source(tag: &str, src: &str) -> String {
  let dir = scratch(tag);
  let vlt = dir.join(format!("{tag}.vlt"));
  std::fs::write(&vlt, src).expect("should write the source");
  // Cloned rather than moved: `Case::drop` deletes the scratch directory, so
  // the field cannot be moved out of it.
  build(&vlt, tag).rust.clone()
}

fn build(source: &Path, tag: &str) -> Case {
  build_with(source, tag, &[])
}

fn build_with(source: &Path, tag: &str, flags: &[&str]) -> Case {
  let dir = scratch(tag);
  let vrs = dir.join(format!("{tag}.vrs"));
  let out = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("build")
    .arg(source)
    .args(flags)
    .arg("-o")
    .arg(&vrs)
    .output()
    .expect("should run the voltaic binary");
  assert!(
    out.status.success(),
    "voltaic build failed on {}:\n{}",
    source.display(),
    String::from_utf8_lossy(&out.stderr)
  );
  // **Voltaic's own diagnostics count too, as of plan 38.** The corpus has
  // always demanded zero *rustc* output; it said nothing about Voltaic's,
  // because until `VLT1001` every Voltaic diagnostic was fatal and
  // `status.success()` covered them all.
  //
  // A warning broke that: `examples/fallible.vlt.md` emitted three `VLT1001`s
  // that nothing noticed. An example is exemplary code, so a lint firing on
  // one is either a bug in the example or a deliberate exception that should
  // say so with the pragma. Plan 38 §10 records it.
  assert!(
    out.stderr.is_empty(),
    "voltaic should emit nothing for an example, got:\n{}\n\
     if a warning is intended, suppress it at the call site and say why",
    String::from_utf8_lossy(&out.stderr)
  );
  let rust = std::fs::read_to_string(&vrs).expect("should read the generated .vrs");
  Case { rust, vrs, dir }
}

/// The accepted surface and the tree's source are the same generation.
///
/// # What was here, and why it is gone
///
/// `mid_turn()` and a `the_surface_has_not_moved_yet` assertion that `ACCEPTS`
/// was `"g1"`. Doc 97 §2.2 predicted that a mixed-generation corpus would break
/// the five gates that parse the compiler's own source, so the mechanism let
/// them **defer** while the surface ran ahead, and row 103 was to re-arm them
/// crate by crate.
///
/// **The cost never came due.** Row 103 leaf 6 measured it at the first crate:
/// with one generation-2 crate and thirteen generation-1 ones, all five gates
/// passed, because the generation-2 spelling is **additive** — `x.f ()` and
/// `x |> .f` are both live, `name Type` and `name : Type` are both live. So the
/// whole migration ran with the full gate armed and `ACCEPTS` untouched.
///
/// It is removed rather than kept as an escape hatch, which was the earlier
/// plan, because after row 102 §3.1 it **cannot fire**: `mid_turn()` required a
/// `g1` line in `seed/GENERATION`, and [`generations`] now rejects one outright —
/// `g1`'s blob is gone, so a line naming it would send `bootstrap.sh` at a file
/// that is not there. A guard whose condition is unreachable is worse than no
/// guard: it reads as protection.
///
/// # Two generations at once, from doc 142 §5.2 (T1)
///
/// While a crossing is under way both blobs exist, and a line may read either
/// `ACCEPTS` or the newest generation — the one the crates are crossing to. Once
/// only one blob is left, every line must read `ACCEPTS` again, which is the
/// state this test enforced before the 4.0 turn.
#[test]
fn the_accepted_surface_matches_the_trees_source() {
  let root = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..");
  let newest = voltaic_lexer::GENERATIONS
    .last()
    .copied()
    .expect("GENERATIONS names at least one generation");
  let blobs: Vec<&str> = voltaic_lexer::GENERATIONS
    .iter()
    .copied()
    .filter(|g| root.join(format!("seed/voltaic-{g}.wasm")).is_file())
    .collect();
  let generations: Vec<String> = generations().into_iter().map(|(_, _, g)| g).collect();
  if blobs.len() > 1 {
    assert!(
      blobs.contains(&voltaic_lexer::ACCEPTS) && blobs.contains(&newest),
      "both `ACCEPTS` (`{}`) and the newest generation (`{newest}`) should have a \
       blob while a crossing is under way; found {blobs:?}",
      voltaic_lexer::ACCEPTS
    );
    assert!(
      generations
        .iter()
        .all(|g| g == voltaic_lexer::ACCEPTS || g == newest),
      "mid-crossing, every crate should be written in `{}` or `{newest}`; got \
       {generations:?}",
      voltaic_lexer::ACCEPTS
    );
  } else {
    assert!(
      generations.iter().all(|g| g == voltaic_lexer::ACCEPTS),
      "with one blob, every crate should be written in the accepted generation \
       `{}`; got {generations:?}",
      voltaic_lexer::ACCEPTS
    );
  }
}

/// The marker has to name a real generation, or `bootstrap.sh` would dispatch to
/// a blob that cannot exist.
#[test]
fn the_accepted_generation_is_one_bootstrap_can_dispatch_to() {
  assert!(
    voltaic_lexer::is_generation(voltaic_lexer::ACCEPTS),
    "`ACCEPTS` is `{}`, which is not a generation",
    voltaic_lexer::ACCEPTS
  );
}
