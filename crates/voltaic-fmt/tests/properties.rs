//! Plan 34 §1.4's two properties, and §1.5's inversion — over every `.vlt` in
//! the repository.
//!
//! These are worth more than any golden. A golden asserts one output and says
//! nothing about either property; these say what the formatter is actually
//! *for*:
//!
//! 1. **Idempotence** — `fmt(fmt(x)) == fmt(x)`. A formatter that oscillates
//!    is maddening to diagnose from a CI diff.
//! 2. **Meaning preservation** — `parse(fmt(x))` is the same program as
//!    `parse(x)`. This is the one Emerald's plan 90 lost: its formatter
//!    re-added parentheses it could not know were redundant, so *"example code
//!    rewritten in the terser style would be silently reverted by the same CI
//!    gate that checked it."*
//! 3. **No text lost** — every comment and attribute survives. Doc 02 §3.2
//!    records Emerald's formatter losing every non-doc comment, and for Voltaic
//!    that would be a product defect, since the same trivia must reach the
//!    `.vrs`.
//!
//! And §1.5: `--check` passing over `examples/` means the hand-written corpus
//! **is** the style guide, rather than the formatter being measured against
//! hand-written expectations.
//!
//! `lexical.vlt` is exempt, by the same declared exemption `examples.rs`
//! carries: it exercises the lexical surface and deliberately does not parse.

use std::path::{Path, PathBuf};

mod support;

/// Plan 02's lexer fixture, which deliberately does not parse. The same
/// exemption `examples.rs` declares, named here rather than silently skipped.
const NOT_PARSEABLE: [&str; 1] = ["lexical.vlt"];

/// UI cases written in a 4.0 spelling the formatter does not print yet: #521's
/// module-scope value, `NAME : T = v` with no `const`, which the formatter
/// writes back with the marker, so the program it parses to changes. Batch 6
/// teaches the formatter the 4.0 form (doc 138 §3.4) and empties this list.
const FOUR_ZERO_SPELLED: [&str; 2] = [
  "module_value_interior.vlt.md",
  "module_value_not_const.vlt.md",
];

/// Programs outside the three corpus directories that `voltaic fmt` used to
/// change the meaning of (Industrial/voltaic#18): a `data` field's type variable
/// printed as the Rust generic the parser stores (`Option<a>` as `Option<A>`,
/// dropping the struct's type parameter), and a guard's block body printed with
/// an inconsistent dedent. Each of the last three was excluded from
/// `vlt-fmt.sh` for it, so they are named here and the fix is held on them.
const FORMERLY_CHANGED: [&str; 5] = [
  "crates/voltaic-fmt/tests/fmt/generic_fields.vlt",
  "crates/voltaic-fmt/tests/fmt/guard_blocks.vlt",
  "crates/voltaic-lattice/tests/kinds/field_escape_rejected.vlt.md",
  "crates/voltaic-driver/tests/specialise/closure_form.vlt.md",
  "benchmarks/pairs/specialised_closure.vlt.md",
];

fn root() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..")
}

/// Every `.vlt` in the repository that is meant to parse — the examples, the
/// UI corpus and the lint corpus together, plus the formatter fixtures that are
/// already canonical. The other `tests/fmt/` inputs are not: they hold the
/// redundant parentheses the formatter exists to drop, so the program changes.
///
/// The UI corpus is included deliberately even though its cases are *invalid*
/// programs: a case that fails to parse is skipped by `parse_source`, and one
/// that parses and then fails a later check is exactly the kind of odd input a
/// formatter should survive.
///
/// Except one kind: a case refused with `VLT0302` (#516), a binder in a member
/// that reuses a field's name or `it`. That is #497's shape, the one the
/// formatter misreads, and `voltaic fmt` now refuses it before formatting
/// (doc 140 §3.6), so the formatter is never asked to.
fn sources() -> Vec<PathBuf> {
  let mut found = Vec::new();
  for dir in [
    root().join("examples"),
    root().join("crates/voltaic-cli/tests/ui"),
    root().join("crates/voltaic-cli/tests/lint"),
  ] {
    let Ok(entries) = std::fs::read_dir(&dir) else {
      continue;
    };
    for entry in entries {
      let path = entry.expect("should read an entry").path();
      if (path.extension().is_some_and(|x| x == "vlt")
        || path.to_string_lossy().ends_with(".vlt.md"))
        && !NOT_PARSEABLE.contains(&path.file_name().unwrap().to_str().unwrap())
        && !FOUR_ZERO_SPELLED.contains(&path.file_name().unwrap().to_str().unwrap())
        && !refused_as_a_field_shadow(&path)
      {
        found.push(path);
      }
    }
  }
  found.push(root().join("crates/voltaic-fmt/tests/fmt/comment_markers.vlt"));
  found.extend(FORMERLY_CHANGED.iter().map(|path| root().join(path)));
  found.sort();
  assert!(found.len() > 20, "expected the corpora, found {found:?}");
  found
}

/// Whether a UI case's expected diagnostic is `VLT0302`.
fn refused_as_a_field_shadow(path: &Path) -> bool {
  let text = path.to_string_lossy();
  let stem = text
    .strip_suffix(".vlt.md")
    .or_else(|| text.strip_suffix(".vlt"))
    .unwrap_or(&text);
  std::fs::read_to_string(format!("{stem}.stderr")).is_ok_and(|stderr| stderr.contains("VLT0302"))
}

/// Format one file, or `None` if it does not parse — which is not a failure
/// here: `tests/ui/` is full of programs that must not.
fn formatted(path: &Path) -> Option<(String, String)> {
  let source = voltaic_lexer::voltaic_text(
    path,
    std::fs::read_to_string(path).expect("should read the case"),
  );
  let program = voltaic_parser::parse_source(&source).ok()?;
  let once = voltaic_fmt::format(&program, &source);
  Some((source, once))
}

#[test]
fn formatting_is_idempotent() {
  for path in sources() {
    let Some((_, once)) = formatted(&path) else {
      continue;
    };
    let reparsed = voltaic_parser::parse_source(&once).unwrap_or_else(|e| {
      panic!(
        "{} did not re-parse after formatting: {e:?}",
        path.display()
      )
    });
    let twice = voltaic_fmt::format(&reparsed, &once);
    assert_eq!(
      once,
      twice,
      "formatting {} is not idempotent",
      path.display()
    );
  }
}

#[test]
fn formatting_preserves_meaning() {
  for path in sources() {
    let Some((source, once)) = formatted(&path) else {
      continue;
    };
    let before = voltaic_parser::parse_source(&source).expect("parsed once already");
    let after = voltaic_parser::parse_source(&once)
      .unwrap_or_else(|e| panic!("{} did not re-parse: {e:?}", path.display()));

    // Spans move when whitespace does, so the comparison is of the printed
    // debug form with spans stripped. Crude, and it compares *everything
    // else* — which is what "the same program" has to mean for a formatter.
    // Where F5 or E4 rewrote the tree (Industrial/voltaic#122), the two trees
    // differ by design in exactly the places `support` folds together.
    assert_eq!(
      support::without_rewrites(&without_spans(&before)),
      support::without_rewrites(&without_spans(&after)),
      "formatting {} changed the program",
      path.display()
    );
  }
}

/// A program's debug form with every span blanked.
///
/// Single-line `{:?}` rather than `{:#?}`, and a scan rather than a line
/// filter — because a pretty-printed span is **four lines**:
///
/// ```text
/// span: (
///     613,
///     640,
/// ),
/// ```
///
/// so dropping the lines that begin `span:` left the numbers behind and the
/// comparison still saw them. The first version of this test failed for that
/// reason and not because any program had changed, which is worth recording:
/// a property test whose normaliser is wrong reports a defect in the subject.
///
/// # And it was wrong a second time, the same way
///
/// **Not every span is behind a `span:` label.** `Pattern::Wildcard(Span)`
/// carries one *positionally*, so it prints as `Wildcard((2132, 2133))` and a
/// scan for `span: (` walks straight past it. Row 99 wave 5 changed
/// `data Celsius = Celsius f64` to `data Celsius f64`, which shifted every
/// later byte offset in `examples/data.vlt.md` by ten — and this test reported that
/// the formatting *changed the program*, naming a `CaseArm` sixty lines away.
///
/// So the normaliser blanks two things: a labelled span, and **any bare
/// `(integer, integer)`**. The second is safe because a span is the only
/// two-integer tuple this AST prints — every other tuple holds nodes, which
/// print as `Name {` or `Name(`.
///
/// The lesson is the one the paragraph above already states, and it took landing
/// twice to stick: when a property test reports that the subject changed, check
/// the normaliser before believing it.
fn without_spans(program: &voltaic_ast::Program) -> String {
  blank_bare_spans(&blank_labelled_spans(&format!("{program:?}")))
}

/// `span: (613, 640)` becomes `span: _`.
fn blank_labelled_spans(text: &str) -> String {
  let mut out = String::with_capacity(text.len());
  let mut rest = text;
  while let Some(at) = rest.find("span: (") {
    out.push_str(&rest[..at]);
    out.push_str("span: _");
    rest = &rest[at + "span: (".len()..];
    // A span holds two integers and no nested parentheses, so the next `)`
    // closes it.
    match rest.find(')') {
      Some(close) => rest = &rest[close + 1..],
      None => break,
    }
  }
  out.push_str(rest);
  out
}

/// `Wildcard((2132, 2133))` becomes `Wildcard(_)` — a span carried positionally.
fn blank_bare_spans(text: &str) -> String {
  let bytes = text.as_bytes();
  let mut out = String::with_capacity(text.len());
  let mut i = 0;
  while i < bytes.len() {
    if bytes[i] == b'('
      && let Some(end) = two_integers(&bytes[i + 1..])
    {
      out.push('_');
      i += 1 + end + 1;
      continue;
    }
    out.push(bytes[i] as char);
    i += 1;
  }
  out
}

/// The offset of the `)` closing `digits, digits`, if that is what follows.
fn two_integers(rest: &[u8]) -> Option<usize> {
  let mut i = 0;
  let digits = |at: usize| -> usize {
    let mut n = at;
    while n < rest.len() && rest[n].is_ascii_digit() {
      n += 1;
    }
    n
  };
  let first = digits(i);
  if first == i {
    return None;
  }
  i = first;
  if !rest[i..].starts_with(b", ") {
    return None;
  }
  i += 2;
  let second = digits(i);
  if second == i {
    return None;
  }
  i = second;
  if rest.get(i) == Some(&b')') {
    Some(i)
  } else {
    None
  }
}

#[test]
fn formatting_loses_no_comments() {
  for path in sources() {
    let Some((source, once)) = formatted(&path) else {
      continue;
    };
    // Counted on the source text rather than the AST, so a comment the
    // formatter failed to attach anywhere is still counted as lost.
    let before = source.matches("--").count();
    let after = once.matches("--").count();
    assert_eq!(
      before,
      after,
      "formatting {} changed the number of `--` markers, so text moved or vanished",
      path.display()
    );
  }
}

/// A comment on a line of its own comes back with the same text and the same
/// marker. Counting `--` cannot see `---` printed as `-- -`, since both hold one
/// `--` (Industrial/voltaic#95), so this compares the lines themselves.
#[test]
fn formatting_keeps_every_comment_line() {
  let comment_lines = |text: &str| -> Vec<String> {
    text
      .lines()
      .map(str::trim)
      .filter(|l| l.starts_with("--"))
      .map(str::to_string)
      .collect()
  };
  for path in sources() {
    let Some((source, once)) = formatted(&path) else {
      continue;
    };
    assert_eq!(
      comment_lines(&source),
      comment_lines(&once),
      "formatting {} rewrote a comment line",
      path.display()
    );
  }
}

/// Plan 34 §1.5: the corpus is the style guide.
#[test]
fn every_example_is_already_canonical() {
  let mut unformatted = Vec::new();
  for path in sources() {
    if !path.to_string_lossy().contains("/examples/") {
      continue;
    }
    // A page is formatted block by block, and its translation is not what the
    // formatter prints: the fences are blank lines in it. `fmt_literate.rs` in
    // `voltaic-cli` holds every literate example to `voltaic fmt` instead.
    if voltaic_lexer::is_literate(&path) {
      continue;
    }
    let Some((source, once)) = formatted(&path) else {
      continue;
    };
    if source != once {
      unformatted.push(path.display().to_string());
    }
  }
  assert!(
    unformatted.is_empty(),
    "these examples are not canonical; run `voltaic fmt` on them and review the diff:\n{}",
    unformatted.join("\n")
  );
}
