//! The compiler reproduces itself: `stage1 == stage2`.
//!
//! Plan 72 leaf 4, and the assertion that makes a binary stage0 safe to trust.
//!
//! # Why this stops being optional once the seed is a blob
//!
//! While each ported crate's generated Rust is **committed**, a reviewer can
//! read the stage0 — it is 6,397 lines of ordinary Rust, and `tests/port.rs`
//! grades it against the `.vlt`. Once that tree is untracked and the stage0 is
//! `seed/voltaic-g1.wasm`, nobody can read it. `tests/blob.rs` then says the blob
//! is the one `SEED.md` claims, which is provenance and not behaviour.
//!
//! What is left is the oldest check in self-hosting: run the compiler, build
//! the compiler it produces, run *that*, and require the two outputs to be
//! identical. CoffeeScript's `cake build:full` is this — it builds twice so
//! the compiler compiles itself with the latest changes — and rustc's
//! stage1/stage2 and GHC's are the same idea at a larger scale.
//!
//! # What the three-way comparison actually proves
//!
//! Three artifacts go in:
//!
//! 1. a committed blob, `seed/voltaic-g2.wasm` or `seed/voltaic-g4.wasm`, the
//!    stage0, run under `wasmtime`;
//! 2. the **native** `voltaic-seed`, which cargo compiled from the crates'
//!    generated `src/` trees;
//! 3. those same trees.
//!
//! Since doc 142 §5.2 (T1) it runs per crate, through the blob that crate's
//! `seed/GENERATION` line dispatches it to, and once more through the g4 blob
//! over every crate.
//!
//! The native binary is therefore *built from* the committed Rust. So asserting
//! `seed(vlt) == native(vlt) == committed` says: the stage0 emits exactly the
//! sources the stage1 compiler was built from, and the stage1 compiler emits
//! exactly the same sources again. That is `stage1 == stage2` — reached without
//! a second cargo build, because the equality on the third artifact is what
//! closes the loop.
//!
//! It would **not** hold if the committed trees and the seed's output had
//! merely been checked separately. The chain needs all three in one assertion,
//! which is why this is not two tests.
//!
//! # What it does not prove
//!
//! That the blob is reproducible from its recipe. `SEED.md` records the
//! command and `devenv.nix` pins `wasm-opt` and rustc, but a toolchain bump
//! moves the bytes legitimately. This is about behaviour, `blob.rs` is about
//! identity, and neither is about reproducibility.

use std::path::Path;
use std::path::PathBuf;
use std::process::Command;

/// The workspace root, from this crate's manifest.
fn workspace_root() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..")
}

/// Every `.rs` under `dir`, relative to it, sorted.
fn rust_files(dir: &Path) -> Vec<PathBuf> {
  let mut found = Vec::new();
  collect(dir, dir, &mut found);
  found.sort();
  found
}

fn collect(root: &Path, dir: &Path, into: &mut Vec<PathBuf>) {
  let Ok(entries) = std::fs::read_dir(dir) else {
    return;
  };
  for entry in entries.flatten() {
    let path = entry.path();
    if path.is_dir() {
      collect(root, &path, into);
    } else if path.extension().is_some_and(|e| e == "rs") {
      into.push(
        path
          .strip_prefix(root)
          .expect("under the root being walked")
          .to_path_buf(),
      );
    }
  }
}

/// rustfmt every file under `dir`, with **this repository's** configuration.
///
/// Not optional and not cosmetic: Voltaic emits for rustfmt's defaults and this
/// repository sets `tab_spaces = 2`, so the committed Rust is the formatted
/// form. `skip_children` because each file is formatted on its own and rustfmt
/// would otherwise try to resolve `mod` declarations that are not there yet.
fn format_tree(dir: &Path) {
  for rel in rust_files(dir) {
    let status = Command::new("rustfmt")
      .args(["--edition", "2024", "--config", "skip_children=true"])
      .arg(dir.join(&rel))
      .status()
      .expect("should run rustfmt — devenv.nix pins it");
    assert!(status.success(), "rustfmt should format {}", rel.display());
  }
}

/// Transpile `vlt` into a fresh directory under `target/`, and format it.
///
/// The directory carries the process id: `stage1_equals_stage2` and
/// `the_g4_blob_reproduces_every_crate` both check every `g4` crate, nextest runs
/// them at once, and with a shared directory one removed it while the other was
/// writing (batch 7 C, once `voltaic-driver` made the overlap long enough).
fn generate(label: &str, vlt: &Path, run: impl FnOnce(&Path, &Path)) -> PathBuf {
  let out = workspace_root()
    .join("target")
    .join(format!("{label}-{}", std::process::id()));
  let _ = std::fs::remove_dir_all(&out);
  std::fs::create_dir_all(&out).expect("should create the output directory");
  run(vlt, &out);
  format_tree(&out);
  out
}

/// `seed/GENERATION`'s crates, each with the generation its line names.
fn listed() -> Vec<(String, String)> {
  let text = std::fs::read_to_string(workspace_root().join("seed/GENERATION"))
    .expect("should read seed/GENERATION");
  text
    .lines()
    .map(|l| l.split('#').next().unwrap_or_default().trim())
    .filter(|l| !l.is_empty())
    .filter_map(|l| {
      let mut parts = l.split_whitespace();
      let name = parts.next()?.to_string();
      let generation = parts.nth(1)?.to_string();
      Some((name, generation))
    })
    .collect()
}

/// The three-way check for one crate through one blob: `seed(vlt) ==
/// native(vlt) == committed`.
fn three_way(generation: &str, name: &str) {
  let root = workspace_root();
  let vlt = root.join("crates").join(name).join("vlt");
  let committed = root.join("crates").join(name).join("src");
  let blob = root.join(format!("seed/voltaic-{generation}.wasm"));

  // ---------------------------------------------------------------- stage0
  let from_seed = generate(
    &format!("voltaic-fixpoint-{generation}-{name}-stage0"),
    &vlt,
    |vlt, out| {
      // **Relative to the preopen, not absolute.** `--dir .` grants exactly one
      // directory, and an absolute host path reaches nothing through it — the
      // seed sees no `.vlt`, writes nothing, and used to exit 0 while doing it.
      // That is how this test found `run.rs`'s missing empty-output check.
      let rel = |p: &Path| {
        p.strip_prefix(&root)
          .expect("every path here is under the workspace root")
          .to_path_buf()
      };
      let run = Command::new("wasmtime")
        .arg("run")
        // WASI grants no filesystem access at all without a preopen, so the
        // seed cannot read one `.vlt` without this. It is not a sandbox
        // convenience, it is the whole interface.
        .args(["--dir", "."])
        .arg(rel(&blob))
        .arg(rel(vlt))
        .arg(rel(out))
        .current_dir(&root)
        .output()
        .expect("should run wasmtime — devenv.nix pins it");
      assert!(
        run.status.success(),
        "the committed {generation} seed should transpile {name}'s source:\n{}",
        String::from_utf8_lossy(&run.stderr)
      );
    },
  );

  // ---------------------------------------------------------------- stage1
  let from_native = generate(
    &format!("voltaic-fixpoint-{generation}-{name}-stage1"),
    &vlt,
    |vlt, out| {
      let run = Command::new(env!("CARGO_BIN_EXE_voltaic-seed"))
        .arg(vlt)
        .arg(out)
        .current_dir(&root)
        .output()
        .expect("should run the native voltaic-seed");
      assert!(
        run.status.success(),
        "the native seed should transpile {name}'s source:\n{}",
        String::from_utf8_lossy(&run.stderr)
      );
    },
  );

  // ------------------------------------------------------------- the loop
  let seed_files = rust_files(&from_seed);
  let native_files = rust_files(&from_native);
  let committed_files = rust_files(&committed);
  assert_eq!(
    seed_files, committed_files,
    "{name}: the committed {generation} seed produces a different set of files than \
     is committed"
  );
  assert_eq!(
    native_files, committed_files,
    "{name}: the native seed produces a different set of files than is committed"
  );

  for rel in &committed_files {
    let stage0 = std::fs::read_to_string(from_seed.join(rel)).expect("should read stage0 output");
    let stage1 = std::fs::read_to_string(from_native.join(rel)).expect("should read stage1 output");
    let want = std::fs::read_to_string(committed.join(rel)).expect("should read committed Rust");

    assert_eq!(
      stage0,
      want,
      "{name}/{} — the **committed {generation} seed** does not emit what is committed. \
       On a clean clone the seed's output is all there is, so this is a crate that would \
       not compile.",
      rel.display()
    );
    assert_eq!(
      stage1,
      stage0,
      "{name}/{} — stage1 and stage2 disagree. The compiler built from the seed's output \
       does not reproduce that output, so the seed and the tree have diverged and one of \
       them is lying about which compiler made it.",
      rel.display()
    );
  }
  let _ = std::fs::remove_dir_all(&from_seed);
  let _ = std::fs::remove_dir_all(&from_native);
}

/// The three-way check, run once per blob over the crates its column names
/// (doc 142 §5.2 step 7). Until T1 this ran over `voltaic-ast` alone through the
/// one blob; with two blobs, each is checked against exactly the crates
/// `bootstrap.sh` will dispatch to it.
fn per_column(generation: &str) -> usize {
  let crates: Vec<String> = listed()
    .into_iter()
    .filter(|(_, g)| g == generation)
    .map(|(name, _)| name)
    .collect();
  for name in &crates {
    three_way(generation, name);
  }
  crates.len()
}

#[test]
fn stage1_equals_stage2() {
  let counted = per_column("g2") + per_column("g4");
  assert_eq!(
    counted,
    listed().len(),
    "every seed/GENERATION line should name g2 or g4, so every crate is checked \
     through the blob that bootstraps it"
  );
}

/// The g4 blob reads every crate, not only those marked `g4`: it parses the 3.x
/// spelling beside the 4.0 one. At T1 no crate is marked `g4`, so without this
/// the per-column run would check the g4 blob over nothing (doc 142 §5.2 step 7).
#[test]
fn the_g4_blob_reproduces_every_crate() {
  let crates = listed();
  assert!(
    !crates.is_empty(),
    "seed/GENERATION names no crates, so this test would assert nothing"
  );
  for (name, _) in &crates {
    three_way("g4", name);
  }
}
