//! The owner's decisions F5 and E4 from Industrial/voltaic#21, the two layout
//! changes that rewrite the tree rather than the whitespace
//! (Industrial/voltaic#122).
//!
//! - **F5** `final_dollar`: a call's one compound argument takes `$`, so
//!   `g (h x)` is printed `g $ h x`. So does the last of several arguments to
//!   a function the file declares (`dollar_several_arguments`): `add 1 (h x)`
//!   is printed `add 1 $ h x`, which the emitter and the driver read as the
//!   same call because they know `add` takes two.
//! - **E4** `receiver_first`: a method call is printed receiver first, so
//!   `.len xs` is `xs.len ()` and `.insert k v m` is `m.insert k v`.
//!
//! Every other fixture under `tests/fmt/rewrites/` is a position where one of
//! the two rewrites would change the program, or would not parse, and so does
//! not happen: an operand of a tighter operator, the last of several arguments
//! to a function the file does not declare, a list's first element, a condition holding a pattern test, an
//! interpolation, a hole, a section, `over`'s function, a
//! method call that is itself called, a composition, and a number receiver.
//! Two more show a rewrite that does happen where it might look unsafe: inside
//! a macro's arguments, and under operators.
//!
//! `implied_subject` is a third rewrite, from Industrial/voltaic#554: a
//! refinement that names its own parameter's member, `(xs where xs.len > 0)`,
//! is printed `(xs where len > 0)`, which the parser reads back as the same tree.
//!
//! Each pair is checked here two ways: the input reaches its `.canonical.vlt`,
//! and the canonical form is a fixed point. The third check, that the input
//! and its canonical form lower to the same Rust, needs the emitter, which this
//! crate does not depend on; it is `crates/voltaic-cli/tests/fmt_rewrites.rs`.

use std::path::PathBuf;

fn fixtures() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("tests/fmt/rewrites")
}

/// Every fixture's stem, read from the directory so a new pair is checked
/// without being listed here.
fn stems() -> Vec<String> {
  let mut found: Vec<String> = std::fs::read_dir(fixtures())
    .expect("the fixture directory should exist")
    .map(|entry| entry.expect("should read an entry").path())
    .filter_map(|path| {
      let name = path.file_name()?.to_str()?.to_string();
      let stem = name.strip_suffix(".vlt")?;
      (!stem.ends_with(".canonical")).then(|| stem.to_string())
    })
    .collect();
  found.sort();
  assert!(
    found.len() >= 14,
    "expected the two rewrites and every position, found {found:?}"
  );
  found
}

fn read(name: &str) -> String {
  let path = fixtures().join(name);
  std::fs::read_to_string(&path).unwrap_or_else(|_| panic!("{} should exist", path.display()))
}

fn format(source: &str, name: &str) -> String {
  let program =
    voltaic_parser::parse_source(source).unwrap_or_else(|e| panic!("{name} should parse: {e:?}"));
  voltaic_fmt::format(&program, source)
}

#[test]
fn each_fixture_reaches_its_canonical_form() {
  for stem in stems() {
    let input = format!("{stem}.vlt");
    let expected_name = format!("{stem}.canonical.vlt");
    let printed = format(&read(&input), &input);
    if std::env::var_os("VOLTAIC_UPDATE").is_some() {
      std::fs::write(fixtures().join(&expected_name), &printed)
        .expect("should write the expectation");
      continue;
    }
    assert_eq!(
      printed,
      read(&expected_name),
      "{input} does not format to {expected_name}"
    );
  }
  assert!(
    std::env::var_os("VOLTAIC_UPDATE").is_none(),
    "updated the canonical forms — review the diff"
  );
}

#[test]
fn each_canonical_form_is_a_fixed_point() {
  for stem in stems() {
    let name = format!("{stem}.canonical.vlt");
    let canonical = read(&name);
    assert_eq!(
      format(&canonical, &name),
      canonical,
      "{name} is not canonical"
    );
  }
}

/// Both rewrites happen in their own fixtures, so a printer that did neither
/// cannot pass the pairs above by leaving every file as it was.
#[test]
fn both_rewrites_happen() {
  let dollar = format(&read("final_dollar.vlt"), "final_dollar.vlt");
  assert!(dollar.contains("twice $ twice $ twice n"), "{dollar}");
  let several = format(
    &read("dollar_several_arguments.vlt"),
    "dollar_several_arguments.vlt",
  );
  assert!(several.contains("add 1 $ twice n"), "{several}");
  assert!(several.contains("i32::max n (twice n)"), "{several}");
  assert!(dollar.contains("(h.f) $ twice n"), "{dollar}");
  let method = format(&read("receiver_first.vlt"), "receiver_first.vlt");
  assert!(method.contains("m.insert 1 2"), "{method}");
  assert!(method.contains("s.trim ().len ()"), "{method}");
  assert!(!method.contains("= .len"), "{method}");
}

/// Industrial/voltaic#554: a refinement naming its own parameter's member is
/// printed with the subject implied, and only that.
#[test]
fn the_refined_subject_is_implied() {
  let printed = format(&read("implied_subject.vlt"), "implied_subject.vlt");
  assert!(printed.contains("head (xs where len > 0)"), "{printed}");
  assert!(printed.contains("(i where i < xs.len)"), "{printed}");
  assert!(printed.contains("(p where p.0 < p.1)"), "{printed}");
  assert!(
    printed.contains("(n where n <= capacity xs && xs.len > 0)"),
    "{printed}"
  );
}
