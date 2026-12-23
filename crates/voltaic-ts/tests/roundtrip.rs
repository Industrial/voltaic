//! The round trip between the two outputs of one `.vlt` (Industrial/voltaic#56, AC 2).
//!
//! `tests/golden/contract.vlt.md` is compiled twice: `voltaic build` writes
//! `contract.vrs`, the Rust included below, and `voltaic ts` writes
//! `contract.ts`. serde and serde_json are dev-dependencies of this crate only;
//! the emitted Rust names them because the fixture imports them, as a user's
//! contract would.
//!
//! Two files under `tests/roundtrip/` carry values between the two sides, one
//! `name<TAB>json` per line:
//!
//! - `rust.jsonl` is what serde writes for the values below. This test fails if
//!   it drifts; `tests/decode/roundtrip.check.ts` runs the guards over every
//!   line and compares each with its own typed value.
//! - `typescript.jsonl` is what `JSON.stringify` writes for the same values,
//!   typed by the generated TypeScript. The decode check fails if it drifts;
//!   this test decodes every line with serde and compares it with its value.
//!
//! `VOLTAIC_UPDATE=1` rewrites `rust.jsonl` and then fails.
//! `crates/voltaic-cli/tests/ts_command.rs` checks that `contract.vrs` is what
//! `voltaic build` writes today.
#![allow(dead_code, unused_imports)]

use std::fmt::Debug;
use std::path::PathBuf;

use serde::de::DeserializeOwned;

include!("golden/contract.vrs");

/// A check that a JSON text decodes to one value.
type Decodes = Box<dyn Fn(&str) -> Result<(), String>>;

/// One value: its name, serde's encoding of it, and a check that a JSON text decodes to it.
struct Case {
  name: &'static str,
  encoded: String,
  decodes: Decodes,
}

fn case<T>(name: &'static str, value: T) -> Case
where
  T: Serialize + DeserializeOwned + PartialEq + Debug + 'static,
{
  Case {
    name,
    encoded: serde_json::to_string(&value).expect("the value should serialize"),
    decodes: Box::new(move |json| {
      let decoded: T = serde_json::from_str(json).map_err(|e| e.to_string())?;
      if decoded == value {
        Ok(())
      } else {
        Err(format!("decoded {decoded:?}, expected {value:?}"))
      }
    }),
  }
}

fn point() -> Point {
  Point { x: 1.5, y: -2.0 }
}

fn cases() -> Vec<Case> {
  let tree = Tree::Node(
    Box::new(Tree::Leaf),
    Box::new(Tree::Node(Box::new(Tree::Leaf), Box::new(Tree::Leaf))),
  );
  let rows: Row<Point> = Page {
    items: vec![point(), Point { x: 0.0, y: 0.25 }],
    next: None,
    label: String::from("points"),
  };
  let segment = Shape::Segment(point(), Point { x: 3.0, y: 4.0 });
  vec![
    case("point", point()),
    case("meters", Meters(42)),
    case("marker", Marker),
    case("percent", Percent(100)),
    case("level", Level::Mid),
    case("shape_dot", Shape::Dot),
    case("shape_circle", Shape::Circle(2.5)),
    case("shape_segment", segment.clone()),
    case(
      "shape_rect",
      Shape::Rect {
        wide: 2.0,
        tall: 3.5,
      },
    ),
    case("tree", tree.clone()),
    case::<Pair>("pair", (7, String::from("seven"))),
    case(
      "page",
      Page::<u8, bool> {
        items: vec![1, 2, 255],
        next: Some(3),
        label: true,
      },
    ),
    case("row", rows.clone()),
    case("outcome_done", Outcome::<Point, String>::Done(point())),
    case(
      "outcome_failed",
      Outcome::<Point, String>::Failed {
        code: 404,
        detail: String::from("gone"),
      },
    ),
    case("outcome_pending", Outcome::<u8, u8>::Pending),
    case(
      "order",
      Order {
        id: 7,
        level: Level::High,
        length: Meters(9007199254740991),
        done: Percent(40),
        marker: Marker,
        note: Some(String::from("a \"quoted\" note\n")),
        tags: vec![String::from("a"), String::from("b")],
        stock: BTreeMap::from([(String::from("bolts"), -3), (String::from("nuts"), 12)]),
        pair: (1, String::from("one")),
        initial: 'é',
        shipped: false,
        shape: segment,
        tree,
        nothing: (),
        rows,
        result: Outcome::Done(vec![Level::Low, Level::High]),
      },
    ),
  ]
}

fn carried(name: &str) -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/roundtrip")
    .join(name)
}

fn lines(name: &str) -> Vec<(String, String)> {
  let path = carried(name);
  std::fs::read_to_string(&path)
    .unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
    .lines()
    .map(|line| {
      let (name, json) = line
        .split_once('\t')
        .unwrap_or_else(|| panic!("`{line}` should be name<TAB>json"));
      (name.to_string(), json.to_string())
    })
    .collect()
}

#[test]
fn serde_writes_the_json_the_guards_are_run_over() {
  let actual: String = cases()
    .iter()
    .map(|case| format!("{}\t{}\n", case.name, case.encoded))
    .collect();
  let path = carried("rust.jsonl");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&path, &actual).expect("should write the encoded values");
    panic!(
      "rewrote {} — review the diff rather than absorbing it",
      path.display()
    );
  }
  let expected = std::fs::read_to_string(&path)
    .unwrap_or_else(|e| panic!("should read {}: {e}", path.display()));
  assert_eq!(actual, expected, "serde's encoding of the contract changed");
}

fn decodes_every_line_of(name: &str) {
  let cases = cases();
  let lines = lines(name);
  let carried: Vec<&str> = lines.iter().map(|(name, _)| name.as_str()).collect();
  let expected: Vec<&str> = cases.iter().map(|case| case.name).collect();
  assert_eq!(
    carried, expected,
    "{name} should carry every value, in order"
  );
  for (case, (_, json)) in cases.iter().zip(&lines) {
    if let Err(reason) = (case.decodes)(json) {
      panic!(
        "{name}: `{}` did not decode from {json}: {reason}",
        case.name
      );
    }
  }
}

#[test]
fn serde_decodes_what_serde_wrote() {
  decodes_every_line_of("rust.jsonl");
}

#[test]
fn serde_decodes_what_the_typescript_side_wrote() {
  decodes_every_line_of("typescript.jsonl");
}
