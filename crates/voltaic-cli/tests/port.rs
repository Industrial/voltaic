//! The crates written in Voltaic — plans 68 and 69.
//!
//! `crates/<crate>/vlt/**/*.vlt` is the **source**; the `.rs` under
//! `crates/<crate>/src/` is generated from it, and cargo compiles that exactly
//! as it compiled the hand-written Rust. So the whole workspace and all of its
//! tests run against Voltaic-generated code, which is the assertion plan 48's
//! port could not make: a module lifted out of a crate cannot resolve
//! `crate::Stmt`, so its oracle had to be `syn::parse_file` rather than rustc.
//!
//! **The generated `.rs` is no longer committed** — plan 72 leaf 5 untracked
//! it, and `./bootstrap.sh` regenerates it from `seed/voltaic-g1.wasm` on a clean
//! clone. This test is unaffected in mechanism and *more* load-bearing in
//! consequence: see the regeneration note below.
//!
//! # One harness, a list of crates
//!
//! Plan 69 leaf 0. This file hard-coded `voltaic-ast` in five places, and a
//! second copy of its four assertions for `voltaic-fmt` would be the
//! one-predicate-two-positions defect plan 34 §10.31 found five times and plan
//! 61 found again. `seed/GENERATION` is the list; everything below iterates it.
//!
//! # Why a test and not a `build.rs`
//!
//! Plan 68 §1.2. `compile_dir` lives in `voltaic-driver`, which depends on
//! `voltaic-ast` — a build script there is a dependency cycle cargo rejects.
//! Plan 09 built that path for a *user's* crate, where no cycle exists, and
//! `examples/cargo-project/` is its witness.
//!
//! Regeneration being a test rather than a build step catches both failure
//! directions with one assertion: a `.vlt` edited without regenerating, and a
//! hand edit to the generated Rust.
//!
//! The second direction got harder to see at plan 72 leaf 5 and this test got
//! more important for it. While the tree was committed, a hand edit showed up
//! in `git status`; now the files are **untracked**, so git says nothing and
//! this assertion is the only thing that can tell. A local edit to
//! `crates/voltaic-ast/src/expr.rs` is invisible to every other check in the
//! repository.
//!
//! ```bash
//! VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test port
//! ```
//!
//! # The rustfmt step, and why it is not optional
//!
//! Voltaic's output targets rustfmt's **defaults** — four-space indentation —
//! and this repository's `rustfmt.toml` sets **two**, because that governs
//! Voltaic's own source. A generated file committed into `src/` is graded by the
//! repository's config like every other file there, so the pipeline is
//! `voltaic build` *and then* rustfmt with the repo's config. rustfmt is
//! deterministic, so the result is still byte-exact.
//!
//! `support::rustfmt` deliberately formats **outside** the tree to grade the
//! emitter against rustfmt's defaults (plan 04's probe is why). This needs the
//! opposite, so it runs rustfmt in place.

mod isolated_git;
mod support;

use std::path::{Path, PathBuf};
use std::process::Command;

fn workspace_root() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..")
}

/// The ported crates, from `seed/GENERATION` via [`support`]. `bootstrap.sh`,
/// `bootstrap.rs` and `docs/CONFORMANCE.md` read the same file, which is why
/// the list is not declared here — it was declared in four places, and three
/// of them were stale when `voltaic-diag` landed.
use support::ported;

/// Every `.vlt` of the port, with the `.rs` it generates.
///
/// The mirror is one file for one file and the same relative path. Plan 91
/// retired one-construct-per-file, so what the mirror now carries across is
/// `directory_structure`'s three surviving checks and `line_cap` — all of
/// which scan `crates/**/src/**/*.rs` and so grade the **generated** tree,
/// correctly, since the rules are about the Rust module tree.
fn pairs() -> Vec<(PathBuf, PathBuf)> {
  ported().iter().flat_map(|(c, _)| pairs_of(c)).collect()
}

/// Where one ported crate's Voltaic source lives.
///
/// This and [`src_root`] are the **only** two places that know the layout.
/// `the_vlt_tree_mirrors_the_rust_tree` used to build the `.vlt` path itself,
/// which meant plan 70's move to `crates/<crate>/vlt/` changed one of two
/// copies and the mirror's reverse direction searched a deleted directory —
/// the one-predicate-two-positions defect plan 34 §10.31 found five times and
/// leaf 0 of plan 69 had just removed from this file's crate name.
fn vlt_root(crate_name: &str) -> PathBuf {
  workspace_root().join("crates").join(crate_name).join("vlt")
}

/// Where the Rust generated from [`vlt_root`] is committed.
fn src_root(crate_name: &str) -> PathBuf {
  workspace_root().join("crates").join(crate_name).join("src")
}

/// One ported crate's `.vlt` sources, each with the `.rs` it generates.
fn pairs_of(crate_name: &str) -> Vec<(PathBuf, PathBuf)> {
  let from = vlt_root(crate_name);
  let into = src_root(crate_name);
  let mut found = Vec::new();
  collect(&from, &mut found);
  found.sort();
  found
    .into_iter()
    .map(|vlt| {
      let rel = support::beside(
        vlt.strip_prefix(&from).expect("under the crate's vlt/"),
        "rs",
      );
      (vlt.clone(), into.join(rel))
    })
    .collect()
}

fn collect(dir: &Path, into: &mut Vec<PathBuf>) {
  let Ok(entries) = std::fs::read_dir(dir) else {
    return;
  };
  for entry in entries.flatten() {
    let path = entry.path();
    if path.is_dir() {
      collect(&path, into);
    } else if path.extension().is_some_and(|e| e == "vlt")
      || path.to_string_lossy().ends_with(".vlt.md")
    {
      into.push(path);
    }
  }
}

/// `voltaic build` on one file, then rustfmt with the repository's config.
///
/// **It reads no signature sidecars** (#791). `bootstrap.sh` runs the seed with
/// no `target/voltaic/sigs`, as CI does before `voltaic sig --import --std`, so a
/// `mut` only std's signatures prove (a cursor stepped inside its own loop) is
/// absent from the bootstrapped tree. Generating with the cache in view made
/// this test and `VOLTAIC_UPDATE=1` agree with a warm checkout and disagree with
/// a clean clone, which rustc then rejected with E0596. `CARGO_TARGET_DIR`
/// points the compiler's `sigs_dir` at a directory that holds none, so this
/// generates exactly what the bootstrap does, whatever the local cache holds.
fn generate(vlt: &Path) -> String {
  let hermetic = workspace_root().join("target/voltaic-port-hermetic");
  let out = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .env("CARGO_TARGET_DIR", &hermetic)
    .arg("build")
    .arg(vlt)
    .output()
    .expect("should run voltaic build");
  assert!(
    out.status.success(),
    "{} should transpile:\n{}",
    vlt.display(),
    String::from_utf8_lossy(&out.stdout)
  );
  let vrs = support::beside(vlt, "vrs");
  let rust = std::fs::read_to_string(&vrs).expect("should read the generated .vrs");
  support::rustfmt_in_place(&rust)
}

/// Restores every crate's live `src/` from the aside directory when dropped,
/// so a panic or an early return cannot leave the tree swapped.
struct Swapped {
  root: PathBuf,
  aside: PathBuf,
  crates: Vec<String>,
}

impl Drop for Swapped {
  fn drop(&mut self) {
    for name in &self.crates {
      let live = self.root.join("crates").join(name).join("src");
      let kept = self.aside.join(name);
      if kept.exists() {
        std::fs::remove_dir_all(&live).ok();
        std::fs::rename(&kept, &live).ok();
      }
    }
  }
}

/// Whether the whole staged generation compiles, checked **before** any of it
/// replaces what is on disk (#610).
///
/// Every crate's live `src/` is moved aside and its staged tree put in its
/// place, so a crate is checked against the **new** generation of the crates
/// it depends on, not the old one. `cargo check -p <crate>` then runs in
/// `seed/GENERATION` order, and the originals are restored whatever the
/// answer is. Returns the first crate that fails.
fn staged_generation_compiles(root: &Path, names: &[String], staging: &Path) -> Option<String> {
  let aside = root.join("target/voltaic-port-live");
  std::fs::remove_dir_all(&aside).ok();
  std::fs::create_dir_all(&aside).ok()?;
  let mut guard = Swapped {
    root: root.to_path_buf(),
    aside: aside.clone(),
    crates: Vec::new(),
  };
  for name in names {
    let live = root.join("crates").join(name).join("src");
    if std::fs::rename(&live, aside.join(name)).is_err() {
      return Some(name.clone());
    }
    guard.crates.push(name.clone());
    if std::fs::rename(staging.join(name), &live).is_err() {
      return Some(name.clone());
    }
  }
  for name in names {
    let ok = Command::new("cargo")
      .args(["check", "-p", name, "--quiet"])
      .current_dir(root)
      .status()
      .is_ok_and(|s| s.success());
    if !ok {
      for n in names {
        let live = root.join("crates").join(n).join("src");
        std::fs::rename(&live, staging.join(n)).ok();
      }
      return Some(name.clone());
    }
  }
  for n in names {
    let live = root.join("crates").join(n).join("src");
    std::fs::rename(&live, staging.join(n)).ok();
  }
  None
}
/// Criterion 1 and 4's other half: the trees are the same shape.
///
/// Both directions. A `.vlt` with no `.rs` means the port was never
/// regenerated; a `.rs` with no `.vlt` means a file was added to the crate in
/// Rust, which is the failure mode this row exists to prevent — the crate is
/// written in Voltaic now, and a hand-written module would compile and silently
/// not be.
#[test]
fn the_vlt_tree_mirrors_the_rust_tree() {
  let pairs = pairs();
  assert!(
    !pairs.is_empty(),
    "each ported crate's vlt/ should hold its source"
  );

  let mut missing = Vec::new();
  for (vlt, rs) in &pairs {
    if !rs.exists() {
      missing.push(format!(
        "  {} has no generated {}",
        vlt.display(),
        rs.display()
      ));
    }
  }

  let mut unported = Vec::new();
  let crates = ported();
  for (crate_name, _) in &crates {
    let src = src_root(crate_name);
    let mut rust = Vec::new();
    collect_rs(&src, &mut rust);
    for path in rust {
      let rel = path
        .strip_prefix(&src)
        .expect("under src")
        .with_extension("vlt");
      if !support::has_source(&vlt_root(crate_name).join(&rel)) {
        unported.push(format!("  {} has no .vlt source", path.display()));
      }
    }
  }

  assert!(
    missing.is_empty() && unported.is_empty(),
    "the port's trees have drifted:\n{}\n{}",
    missing.join("\n"),
    unported.join("\n")
  );
}

fn collect_rs(dir: &Path, into: &mut Vec<PathBuf>) {
  let Ok(entries) = std::fs::read_dir(dir) else {
    return;
  };
  for entry in entries.flatten() {
    let path = entry.path();
    if path.is_dir() {
      collect_rs(&path, into);
    } else if path.extension().is_some_and(|e| e == "rs") {
      into.push(path);
    }
  }
}

/// Criterion 4: regenerating reproduces what is committed.
#[test]
fn the_port_regenerates_the_committed_rust() {
  if support::skip_without_rustc("the_port_regenerates_the_committed_rust") {
    return;
  }
  if !support::rustfmt_available() {
    eprintln!("skipping the_port_regenerates_the_committed_rust: no rustfmt");
    return;
  }

  let updating = std::env::var("VOLTAIC_UPDATE").is_ok();
  let mut stale = Vec::new();
  let mut fresh = Vec::new();
  for (vlt, rs) in pairs() {
    let generated = generate(&vlt);
    if updating {
      fresh.push((rs, generated));
      continue;
    }
    let committed = std::fs::read_to_string(&rs).unwrap_or_default();
    if committed != generated {
      stale.push(rs.display().to_string());
    }
  }

  // **Nothing is written until the whole generation compiles.**
  //
  // Found the hard way: recording a generation with three rustc errors in it
  // wrote broken Rust into `crates/voltaic-ast/src/`, and `voltaic-ast` is the
  // dependency root — so `cargo run -p voltaic-cli` could no longer build the
  // compiler that would regenerate it. `git checkout -- crates/voltaic-ast/src/`
  // is the recovery, and it works only because the generated Rust is
  // **committed**: doc 02 §4.8's *"commit the generated `.vrs` so the
  // bootstrap never breaks"* earning its keep.
  //
  // So the files go to a staging directory, `cargo check -p voltaic-ast` runs
  // against them, and only then do they replace what is committed. A
  // generation that does not compile is reported and discarded, which leaves
  // the bootstrap exactly as it was.
  if updating {
    let root = workspace_root();
    let crates = ported();
    let staging_root = root.join("target/voltaic-port-staging");
    std::fs::remove_dir_all(&staging_root).ok();
    let mut mine_by_crate: Vec<(String, Vec<&(PathBuf, String)>)> = Vec::new();
    for (crate_name, _) in &crates {
      let into = root.join("crates").join(crate_name).join("src");
      let mine: Vec<&(PathBuf, String)> = fresh
        .iter()
        .filter(|(rs, _)| rs.starts_with(&into))
        .collect();
      for (rs, text) in &mine {
        let rel = rs.strip_prefix(&into).expect("under the crate's src");
        let at = staging_root.join(crate_name).join(rel);
        std::fs::create_dir_all(at.parent().expect("a parent")).expect("should create it");
        std::fs::write(&at, text).expect("should stage the generated Rust");
      }
      std::fs::create_dir_all(staging_root.join(crate_name)).expect("should create it");
      mine_by_crate.push((crate_name.to_string(), mine));
    }
    let names: Vec<String> = mine_by_crate.iter().map(|(n, _)| n.clone()).collect();
    let broken = staged_generation_compiles(&root, &names, &staging_root);
    assert!(
      broken.is_none(),
      "the generated `{}` does not compile, so nothing was written for any \
       crate: every `crates/*/src/` is untouched and the bootstrap still \
       works. The staged output is under target/voltaic-port-staging/.",
      broken.unwrap_or_default()
    );
    for (_, mine) in &mine_by_crate {
      for (rs, text) in mine {
        if let Some(parent) = rs.parent() {
          std::fs::create_dir_all(parent).expect("should create the module directory");
        }
        std::fs::write(rs, text).expect("should write the generated Rust");
      }
    }
  }

  assert!(
    updating || stale.is_empty(),
    "these generated files no longer match their .vlt source:\n  {}\n\
     Either the .vlt was edited without regenerating, or the .rs was edited by \
     hand — the .vlt is the source. Regenerate with:\n  \
     VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test port",
    stale.join("\n  ")
  );
  assert!(
    !updating,
    "regenerated the port — review the diff rather than absorbing it"
  );
}

/// The only `.vlt` files in the port allowed an inline-Rust block, with the
/// reason each one needs it.
///
/// **Doc 02 §4.8's answer is "almost", and this list is the "almost".** The
/// criterion asks whether the compiler's source is expressible *without* the
/// hatch; plan 81 measured the first construct for which it is not, so the
/// assertion below changed from "none" to "exactly these" rather than being
/// dropped. An undeclared hatch still fails, which is the whole of what the
/// check was for.
///
/// `docs/CONFORMANCE.md` publishes the same finding as a blocker, because a
/// number in a generated document is harder to forget than a list in a test.
const HATCH_ALLOWED: &[(&str, &str)] = &[
  (
    "crates/voltaic-emit/vlt/expr.vlt.md",
    "`thread_local!`'s body is a `static` declaration, and a Voltaic macro \
     argument is an *expression* (plan 64 §6). The table must be \
     thread-local — the suite's parallel tests must not see each other's \
     files — and a plain `static` cannot hold a `RefCell`, which is not \
     `Sync`. This one is the arity table",
  ),
  (
    "crates/voltaic-emit/vlt/method.vlt.md",
    "the same `thread_local!` again, for the same reason, over the set of spans \
     the solver resolved to method calls. Doc 87 §2.2 makes that the solver's \
     answer and the emitter's question, and an ambient scope is how this \
     emitter already receives an answer it cannot thread",
  ),
  (
    "crates/voltaic-emit/vlt/binding.vlt.md",
    "the same `thread_local!`, for the same reason, twice: over \
     `BindingTable` and over a `Cell<BindMode>`",
  ),
  (
    "crates/voltaic-emit/vlt/pattern.vlt.md",
    "the same `thread_local!`, for the same reason, over a \
     `RefCell<SynonymTable>` — plan 87's pattern synonyms. **Every table \
     here has one shape.** That is the finding rather than separate \
     concessions: every ambient table the emitter installs at \
     `emit_with_map` needs this hatch, so closing plan 81's \
     `macro_item_argument` gap would retire all of them at once. Plan 89's \
     `TemplateTable` was one more, until plan 98 deleted `deriving template` \
     (Industrial/voltaic#31)",
  ),
  (
    "crates/voltaic-fmt/vlt/format.vlt.md",
    "the emitter's arity table again, for the same reason. The formatter \
     prints `f a (g x)` as `f a $ g x` only where the emitter folds the \
     second spelling back into one call, which is a function whose arity \
     the file declares, so it asks the same table the emitter asks \
     (Industrial/voltaic#122)",
  ),
  (
    "crates/voltaic-driver/vlt/scope.vlt.md",
    "the same `thread_local!`, for the same reason, over a `Cell<bool>`: \
     `ShadowReading`, which holds #511's reading of `=` off while the \
     migrator builds the side of a file before `shadow_rename`, as 3.x read \
     it. `transpile_admitting` cannot thread a flag through `analyse_at`, so \
     the reading is ambient, as the emitter's tables are",
  ),
  (
    "crates/voltaic-lattice/vlt/prelude.vlt.md",
    "the same `thread_local!`, for the same reason, over a `Cell<bool>`: \
     `PropagationReading`, 3.x's reading of propagation, under which only a \
     file carrying `@!voltaic::propagate` propagates, held while the migrator \
     builds a 3.x file (#513). Lattice and the driver both ask it, and \
     neither is handed a flag by `transpile_admitting`",
  ),
  (
    "crates/voltaic-driver/vlt/dependency.vlt.md",
    "the same `thread_local!`, for the same reason, over a `Cell<bool>`: \
     `StdHidden`, which reads the sigs directory as holding no standard-library \
     sidecar while the `mut` rewrite asks what a clean clone's bootstrap would \
     infer (#697). The inference reaches `dependency_signatures` through \
     `fold`, `annotate` and `borrow`, none of which can be handed a flag",
  ),
  (
    "crates/voltaic-driver/vlt/names.vlt.md",
    "the same `thread_local!`, for the same reason, over a `RefCell<Option<String>>`: \
     `SourceInHand`, the text `resolve_names` reads instead of the file while the \
     migrator gates a rewrite it has not written yet (#708). `resolve_names` is \
     reached through `analyse_with`, whose callers in five crates have no text \
     to hand it",
  ),
  (
    "crates/voltaic-driver/vlt/hash.vlt.md",
    "the same `thread_local!`, for the same reason, over a `RefCell<Vec<…>>`: \
     `NORMALISED`, each file's normalised definitions remembered with the text \
     they were read from, so that writing every interface file of a crate in one \
     run normalises each source once (#529). `hash_files` is reached through \
     `complete_interface` from the command line, which has no store to hand it",
  ),
  (
    "crates/voltaic-driver/vlt/cache.vlt.md",
    "a `static` counter, which 4.0 spells as a `rust` block (doc 141 §5, #524, \
     the migrator's `hatch`): `NEXT`, the test-only `AtomicUsize` that names \
     each scratch directory",
  ),
  (
    "crates/voltaic-driver/vlt/check.vlt.md",
    "the same `static` counter, for the same reason: `NEXT`, the \
     `AtomicUsize` that names `ScratchDir`'s directories",
  ),
  (
    "crates/voltaic-driver/vlt/compile_dir.vlt.md",
    "the same `static` counter, for the same reason: the test-only `NEXT`",
  ),
  (
    "crates/voltaic-lsp/vlt/evaluations.vlt.md",
    "the same `static` counter, for the same reason: `NEXT`, the \
     `AtomicUsize` that names each evaluation round's scratch directory",
  ),
  (
    "crates/voltaic-cli/vlt/session.vlt.md",
    "the same `static` counter, for the same reason: `NEXT`, the \
     `AtomicUsize` that names each REPL session's scratch directory",
  ),
  (
    "crates/voltaic-cli/vlt/watch_command.vlt.md",
    "the same `static` counter, for the same reason: the test-only `NEXT`",
  ),
  (
    "crates/voltaic-driver/vlt/refine.vlt.md",
    "two `static` solver sessions, which 4.0 spells as `rust` blocks for the \
     same reason (doc 141 §5, #524): `SESSION` and `BITS`, each a \
     `Mutex<Option<Session>>` kept open across files",
  ),
];

/// Criterion 7: no *undeclared* escape hatch anywhere in the port.
///
/// Doc 02 §4.8's criterion is that the compiler's source is expressible
/// **without** inline Rust, so an undeclared `rust` block would make the claim
/// vacuous. Plan 48 asserts the same thing for `clause.vlt` by looking at the
/// generated output; this looks at the source, which is stricter — plan 64
/// leaf 4 gave the hatch an expression position, and `rust("` no longer
/// appears in everything it generates.
///
/// **The line must also hold `"""`.** Testing for the bare word `rust` read
/// it inside a *string*: `test "translates the one escape rust lacks"` is a
/// test's own description, and the heuristic stripped `--` comments and
/// nothing else. The hatch's spelling is the keyword followed by a verbatim
/// block in both positions, so both halves are required — plan 81 found it on
/// a file that uses no hatch at all.
#[test]
fn the_port_uses_no_undeclared_escape_hatch() {
  let mut offenders = Vec::new();
  for (vlt, _) in pairs() {
    let shown = vlt.display().to_string().replace('\\', "/");
    if HATCH_ALLOWED.iter().any(|(f, _)| shown.ends_with(f)) {
      continue;
    }
    let text = voltaic_driver::voltaic_text(
      &vlt,
      std::fs::read_to_string(&vlt).expect("should read the port source"),
    );
    for (n, line) in text.lines().enumerate() {
      let code = line.split("--").next().unwrap_or("");
      if code.split_whitespace().any(|w| w == "rust") && code.contains("\"\"\"") {
        offenders.push(format!("  {}:{}", vlt.display(), n + 1));
      }
    }
  }
  assert!(
    offenders.is_empty(),
    "the port reaches for an undeclared inline-Rust escape hatch:\n{}\n\
     Doc 02 §4.8's criterion is that the source is expressible *without* it. \
     If a construct genuinely has no Voltaic spelling, add it to \
     `HATCH_ALLOWED` with the reason and record it in docs/CONFORMANCE.md.",
    offenders.join("\n")
  );
}

/// Every hatch allowance names a file that exists **and** holds a hatch.
///
/// A stale allowance is how a narrowed check quietly becomes no check at all,
/// which is the same hazard `no_literal_expectations.rs` guards for its own
/// list.
#[test]
fn every_hatch_allowance_is_used() {
  let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("..")
    .join("..");
  let mut offenders = Vec::new();
  for (path, reason) in HATCH_ALLOWED {
    assert!(!reason.is_empty(), "{path} has no reason");
    let full = root.join(path);
    let Ok(text) = std::fs::read_to_string(&full) else {
      offenders.push(format!("  {path} does not exist"));
      continue;
    };
    let hatched = text.lines().any(|line| {
      let code = line.split("--").next().unwrap_or("");
      code.split_whitespace().any(|w| w == "rust") && code.contains("\"\"\"")
    });
    if !hatched {
      offenders.push(format!("  {path} no longer holds an inline-Rust block"));
    }
  }
  assert!(
    offenders.is_empty(),
    "the hatch allowance list has drifted:\n{}",
    offenders.join("\n")
  );
}

/// **A ported crate's `.vlt` is in git.** The mirror of
/// `bootstrap.rs`'s `the_generated_trees_are_ignored`: one asserts the
/// generated Rust is *not* tracked, and until plan 75 nothing asserted the
/// source *is*.
///
/// Plan 75 added `voltaic-fuzz` to `seed/GENERATION`, regenerated it, and got a green
/// clippy and a green port suite with the whole `.vlt` tree untracked. The
/// failure surfaced in the clean-clone test — *"crates/voltaic-fuzz/vlt is
/// missing, so voltaic-fuzz has no source to generate from"* — which is late,
/// and reads as a bootstrap problem rather than a forgotten `git add`.
#[test]
fn every_ported_crates_vlt_is_tracked() {
  let root = workspace_root();
  let mut missing = Vec::new();
  for (crate_name, _) in &ported() {
    let dir = format!("crates/{crate_name}/vlt");
    let listed = isolated_git::git()
      .args(["ls-files", "--", &dir])
      .current_dir(&root)
      .output()
      .expect("should run git ls-files");
    let count = String::from_utf8_lossy(&listed.stdout).lines().count();
    let on_disk = pairs()
      .iter()
      .filter(|(vlt, _)| vlt.starts_with(root.join(&dir)))
      .count();
    if count < on_disk {
      missing.push(format!("  {dir}: {on_disk} files, {count} tracked"));
    }
  }
  assert!(
    missing.is_empty(),
    "a ported crate's `.vlt` is its source and must be in git — a clean clone \
     has nothing to bootstrap from otherwise:\n{}\n\
     Run `git add` on the listed directories.",
    missing.join("\n")
  );
}
