//! #455: the report's throughput pass transpiles every example.
//!
//! `cargo run -p voltaic-bench` panicked in the emitter on an example whose
//! `do` only the driver's `specialise` pass resolves, because `transpile`
//! parsed and emitted with no analysis in between. This walks the same corpus
//! the report does, so an example the bench cannot transpile fails here rather
//! than in the regeneration of `benchmarks/REPORT.md`.

use std::path::Path;
use voltaic_bench::transpile;

#[test]
fn every_example_the_report_times_transpiles() {
  let examples = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../examples");
  let mut paths: Vec<_> = std::fs::read_dir(&examples)
    .expect("examples/ is readable")
    .filter_map(Result::ok)
    .map(|entry| entry.path())
    .filter(|path| voltaic_driver::is_voltaic(path))
    .filter(|path| path.file_name().is_some_and(|n| n != "lexical.vlt"))
    .collect();
  paths.sort();
  assert!(
    !paths.is_empty(),
    "no examples under {}",
    examples.display()
  );
  let failed: Vec<String> = paths
    .iter()
    .filter(|path| {
      let source = voltaic_driver::voltaic_text(
        path,
        std::fs::read_to_string(path).expect("an example is readable"),
      );
      transpile(&source).is_none()
    })
    .map(|path| path.display().to_string())
    .collect();
  assert!(failed.is_empty(), "the bench cannot transpile: {failed:?}");
}
