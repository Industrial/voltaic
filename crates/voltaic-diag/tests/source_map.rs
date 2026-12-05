//! The `.map` format, through the crate's public API: `render_map` and
//! `parse_map`.
//!
//! Industrial/voltaic#73, from the gaps the #67 round-trip proof found. Version 2
//! escapes `\`, a line break and a carriage return in the source path, so every
//! path survives a round trip; version 1 maps still read, unescaped; and a blank
//! line between records is skipped without being counted.
//!
//! Every map is a file under `tests/maps/`, and each round-trip test checks both
//! directions: what `render_map` writes is the file, and what `parse_map` reads
//! from it is the map.

use std::path::Path;

use voltaic_diag::{MAP_VERSION, Origin, SourceMap, parse_map, render_map};

fn fixture(name: &str) -> String {
  let path = Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/maps")
    .join(format!("{name}.map"));
  std::fs::read_to_string(&path).expect("the fixture should be readable")
}

fn origin(src_line: usize, src_col: usize, gen_col: usize) -> Origin {
  Origin {
    span: (0, 0),
    src_line,
    src_col,
    gen_col,
  }
}

fn two_records(path: &str) -> SourceMap {
  SourceMap::new(path, vec![Some(origin(1, 1, 1)), None])
}

fn round_trips(name: &str, path: &str) {
  let map = two_records(path);
  let text = render_map(&map);
  assert_eq!(text, fixture(name), "render_map writes {name}.map");
  assert_eq!(parse_map(&text), Ok(map), "{name}.map reads back");
}

#[test]
fn the_format_is_version_2() {
  assert_eq!(MAP_VERSION, 2);
}

#[test]
fn a_path_holding_a_line_break_round_trips() {
  round_trips("line_break", "a\nb.vlt");
}

#[test]
fn a_path_holding_a_carriage_return_round_trips() {
  round_trips("carriage_return", "a\rb.vlt");
}

#[test]
fn a_path_ending_in_a_carriage_return_round_trips() {
  round_trips("trailing_carriage_return", "a.vlt\r");
}

#[test]
fn a_path_holding_a_backslash_round_trips() {
  round_trips("backslash", "C:\\a.vlt");
}

#[test]
fn a_path_holding_every_escape_and_spaces_round_trips() {
  round_trips("every_escape", " a\\n \r\n.vlt\\");
}

#[test]
fn a_version_1_map_reads_its_path_unescaped() {
  let map = parse_map(&fixture("version_1_backslash")).expect("a version 1 map should read");
  assert_eq!(map.source_path, "C:\\a.vlt");
  assert_eq!(map, two_records("C:\\a.vlt"));
}

#[test]
fn a_malformed_escape_is_refused() {
  let err = parse_map(&fixture("malformed_escape")).expect_err("should fail");
  assert!(err.contains("malformed escape"), "{err}");
}

#[test]
fn a_trailing_backslash_is_refused() {
  let err = parse_map(&fixture("trailing_backslash")).expect_err("should fail");
  assert!(err.contains("malformed escape"), "{err}");
}

#[test]
fn a_blank_line_between_records_is_skipped() {
  let map = parse_map(&fixture("blank_lines")).expect("blank lines should be skipped");
  assert_eq!(
    map,
    SourceMap::new(
      "a.vlt",
      vec![Some(origin(1, 1, 1)), None, Some(origin(2, 3, 5))]
    )
  );
}

#[test]
fn a_version_past_this_one_is_refused() {
  let err = parse_map(&fixture("version_3")).expect_err("should fail");
  assert!(err.contains("version 3"), "{err}");
}

#[test]
fn a_span_is_not_stored() {
  let map = SourceMap::new(
    "a.vlt",
    vec![
      Some(Origin {
        span: (10, 15),
        ..origin(1, 1, 1)
      }),
      None,
    ],
  );
  let read = parse_map(&render_map(&map)).expect("should parse");
  assert_eq!(read, two_records("a.vlt"));
}
