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
