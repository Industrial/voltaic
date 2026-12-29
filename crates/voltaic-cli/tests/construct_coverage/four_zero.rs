//! The witnesses for batch 4 of Voltaic 4.0 (#512, #514, #518, #519, #520, #521).
//!
//! Split out of `construct_coverage.rs`, which sits at the line cap. Four of
//! these rows are inferences, which delete a spelling rather than add one, so
//! no token run can see them: each is witnessed by the run case that holds the
//! deleted spelling's absence, named by its file, and checked to really omit
//! the word the inference supplies.

use crate::corpus::{Covers, Source, Witness};

/// Whether `file` is the run case `stem`.
fn is_case(file: &Source, stem: &str) -> bool {
  file.name.ends_with(&format!("{stem}.vlt.md"))
}

/// The run case `const_fn_inferred`, whose function signatures carry no `const`
/// (its `const SCALED` is the value that proves the inference).
fn has_an_inferred_const_fn(file: &Source) -> bool {
  is_case(file, "const_fn_inferred")
    && !file
      .text
      .lines()
      .any(|line| line.trim_start().starts_with("const ") && line.contains("->"))
}

/// A line that is `@async` alone, the marker #520 adds.
fn has_an_async_marker(file: &Source) -> bool {
  file.text.lines().any(|line| line.trim() == "@async")
}

/// A module-scope line `NAME : T = v` with no `const` before it.
fn has_a_module_value(file: &Source) -> bool {
  file.text.lines().any(|line| {
    let name = line.strip_prefix("pub ").unwrap_or(line);
    let head: String = name.chars().take_while(|c| *c != ' ').collect();
    !head.is_empty()
      && head.chars().all(|c| c.is_ascii_uppercase() || c == '_')
      && name.contains(" : ")
      && name.contains(" = ")
  })
}

/// The run cases of #514 and #518, which write neither `&` at a call nor `mut`.
fn has_inferred_borrows_and_mut(file: &Source) -> bool {
  (is_case(file, "borrow_inferred_same_file") || is_case(file, "mut_inferred_assign"))
    && !file.spellings.iter().any(|s| s == "mut")
}

/// A path from `std` spelled with `.`, as in `std.fs.read_to_string`.
fn has_a_dotted_path(file: &Source) -> bool {
  file.text.contains("std.fs.") || file.text.contains("std.collections.")
}

/// The run case `move_returned`, whose returned closure is written without `move`.
fn has_an_inferred_move(file: &Source) -> bool {
  is_case(file, "move_returned") && !file.spellings.iter().any(|s| s == "move")
}

/// A line of a `rust` item that opens with `head`: #524 moved `static`,
/// `unsafe fn`, `unsafe trait` and `unsafe impl` into the `rust` block, whose
/// body lexes as one string, so no token run reaches it.
fn has_a_rust_line(file: &Source, head: &str) -> bool {
  file
    .text
    .lines()
    .any(|line| line.trim_start().starts_with(head))
}

/// The 4.0 witness of `unsafe fn`: a `rust` item declaring one.
pub(crate) const RUST_UNSAFE_FN: Witness =
  Witness::Shape("a `rust` item line `unsafe fn …`", |f| {
    has_a_rust_line(f, "unsafe fn ")
  });
/// The 4.0 witness of `static`: a `rust` item declaring one.
pub(crate) const RUST_STATIC: Witness =
  Witness::Shape("a `rust` item line `static NAME: T`", |f| {
    has_a_rust_line(f, "static ")
  });
/// The 4.0 witness of `unsafe trait`: a `rust` item declaring one.
pub(crate) const RUST_UNSAFE_TRAIT: Witness =
  Witness::Shape("a `rust` item line `unsafe trait …`", |f| {
    has_a_rust_line(f, "unsafe trait ")
  });
/// The 4.0 witness of `unsafe impl`: a `rust` item declaring one.
pub(crate) const RUST_UNSAFE_IMPL: Witness =
  Witness::Shape("a `rust` item line `unsafe impl …`", |f| {
    has_a_rust_line(f, "unsafe impl ")
  });

/// Two class blocks for one class under one type, `  Scale f64` and
/// `  Scale u32`: the 4.0 spelling of two impls of one trait (#523).
fn has_two_class_blocks(file: &Source) -> bool {
  let heads: Vec<(&str, &str)> = file
    .text
    .lines()
    .filter_map(|line| {
      let rest = line.strip_prefix("  ").filter(|r| !r.starts_with(' '))?;
      let (class, arg) = rest.trim_end().split_once(' ')?;
      let upper = class.chars().next().is_some_and(|c| c.is_ascii_uppercase());
      (upper && !arg.is_empty() && !arg.contains(' ')).then_some((class, arg))
    })
    .collect();
  heads
    .iter()
    .any(|(c, a)| heads.iter().any(|(d, b)| c == d && a != b))
}

/// The 4.0 witness of two impls of one trait for one type.
pub(crate) const TWO_CLASS_BLOCKS: Witness = Witness::Shape(
  "two class blocks `  Scale f64` and `  Scale u32` under one type",
  has_two_class_blocks,
);
/// The 4.0 `move` closure, `move x -> …` (#507).
pub(crate) const MOVE_CLOSURE: Witness = Witness::Toks(&["move", "«id»", "->"]);
/// The 4.0 assignment to a place that is not a name, `v[0] = 9` (#511).
pub(crate) const PLACE_ASSIGNMENT: Witness = Witness::Toks(&["]", "=", "«int»"]);
/// The 4.0 `let` chain, `| o is Some v and v > 2 =`.
pub(crate) const LET_CHAIN: Witness = Witness::Toks(&["|", "«any»", "is", "«any»", "«any»", "and"]);
/// `break` and `break 'label value`, with `continue` retired (#526).
pub(crate) const BREAK_WITH_VALUE: Witness = Witness::All(&[
  Witness::Toks(&["break"]),
  Witness::Toks(&["break", "«label»", "«id»"]),
]);

pub(crate) const FOUR_ZERO: &[Covers] = &[
  Covers {
    row: "const fn inferred",
    spelling: "a private primitive function written with no `const` (#521)",
    witness: Witness::Shape(
      "`run/const_fn_inferred` with no `const` signature",
      has_an_inferred_const_fn,
    ),
  },
  Covers {
    row: "async inferred, @async",
    spelling: "`@async` above a signature or a binding (#520)",
    witness: Witness::Shape("a line that is `@async` alone", has_an_async_marker),
  },
  Covers {
    row: "A module-scope value NAME : T = v",
    spelling: "`MAX : usize = 1024` at module scope with no `const` (#521)",
    witness: Witness::Shape("a module-scope `NAME : T = v` line", has_a_module_value),
  },
  Covers {
    row: "Borrows and mut inferred",
    spelling: "a bare argument to a `&T` parameter and a binding mutated without `mut` (#514, #518)",
    witness: Witness::Shape(
      "`run/borrow_inferred_same_file` or `run/mut_inferred_assign` with no `mut`",
      has_inferred_borrows_and_mut,
    ),
  },
  Covers {
    row: "Dotted paths std.fs.read_to_string",
    spelling: "`std.fs.read_to_string`, a path separated by `.` (#512)",
    witness: Witness::Shape("a `std` path spelled with `.`", has_a_dotted_path),
  },
  Covers {
    row: "move inferred where a closure escapes",
    spelling: "a returned closure written without `move` (#519)",
    witness: Witness::Shape("`run/move_returned` with no `move`", has_an_inferred_move),
  },
];
