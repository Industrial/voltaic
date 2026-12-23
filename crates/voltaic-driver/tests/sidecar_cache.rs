//! The compile cache's key covers the upstream `.vlt.sig` sidecars.
//!
//! Industrial/voltaic#39 Q3 (`docs/109 - 111 - The Query Layer.md` §5). A file
//! resolves its sibling and workspace imports against their sidecars, not their
//! source, so a cached compile is only as fresh as the sidecars it read. Before
//! this the key was the file's own text, and a changed sidecar replayed a stale
//! resolution.
//!
//! The programs are `tests/sidecar_cache/`'s, copied into a scratch workspace
//! (a `Cargo.toml` beside a `crates/` directory) so the resolver finds them the
//! way it finds a real crate's.

use std::cell::RefCell;
use std::path::{Path, PathBuf};

use voltaic_driver::{CacheReporter, compile_dir_with};

#[derive(Default)]
struct Collect(RefCell<Vec<(String, bool)>>);

impl CacheReporter for Collect {
  fn report(&self, label: &str, hit: bool) {
    self.0.borrow_mut().push((label.to_string(), hit));
  }
}

struct Workspace(PathBuf);

impl Drop for Workspace {
  fn drop(&mut self) {
    std::fs::remove_dir_all(&self.0).ok();
  }
}

impl Workspace {
  fn new(tag: &str) -> Self {
    let root = std::env::temp_dir().join(format!(
      "voltaic-sidecar-cache-{tag}-{}",
      std::process::id()
    ));
    std::fs::remove_dir_all(&root).ok();
    let vlt = root.join("crates/demo/vlt");
    std::fs::create_dir_all(&vlt).expect("should create the scratch crate");
    std::fs::write(root.join("Cargo.toml"), "").expect("should mark the workspace root");
    let fixtures = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/sidecar_cache");
    for entry in std::fs::read_dir(&fixtures).expect("should read the fixtures") {
      let path = entry.expect("an entry").path();
      std::fs::copy(&path, vlt.join(path.file_name().expect("a name")))
        .expect("should copy a fixture");
    }
    Self(root)
  }

  fn src(&self) -> PathBuf {
    self.0.join("crates/demo/vlt")
  }

  fn compile(&self) -> Vec<(String, bool)> {
    let collect = Collect::default();
    compile_dir_with(&self.src(), &self.0.join("out"), &collect).expect("the crate should compile");
    let mut seen = collect.0.into_inner();
    seen.sort();
    seen
  }
}

fn hit(seen: &[(String, bool)], name: &str) -> bool {
  seen
    .iter()
    .find(|(label, _)| label == name)
    .unwrap_or_else(|| panic!("{name} should have been compiled: {seen:?}"))
    .1
}

#[test]
fn an_unchanged_crate_is_served_from_the_cache() {
  let workspace = Workspace::new("unchanged");
  let first = workspace.compile();
  assert!(
    !hit(&first, "caller.vlt.md") && !hit(&first, "callee.vlt.md"),
    "a cold cache misses: {first:?}"
  );
  let second = workspace.compile();
  assert!(
    hit(&second, "caller.vlt.md") && hit(&second, "callee.vlt.md"),
    "nothing changed: {second:?}"
  );
}

#[test]
fn a_changed_sidecar_invalidates_its_dependants() {
  let workspace = Workspace::new("changed");
  workspace.compile();
  let sidecar = workspace.src().join("callee.vlt.md.sig");
  let mut text = std::fs::read_to_string(&sidecar).expect("should read the sidecar");
  text = text.replace("u64 -> u64", "u32 -> u32");
  std::fs::write(&sidecar, text).expect("should rewrite the sidecar");

  let after = workspace.compile();
  assert!(
    !hit(&after, "caller.vlt.md"),
    "the file that imports the changed sidecar recompiles: {after:?}"
  );
  assert!(
    hit(&after, "callee.vlt.md"),
    "a file's own sidecar is not its upstream: {after:?}"
  );
}
