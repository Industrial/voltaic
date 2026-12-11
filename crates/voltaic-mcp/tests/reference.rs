//! The language reference `voltaic_reference` returns, generated and checked.
//!
//! Industrial/voltaic#38: an assistant that has never seen Voltaic learns it in
//! one MCP call. The reference is **generated**, never written by hand, from
//! three sources that are already gated elsewhere:
//!
//! - `docs/GRAMMAR.md` §1, whose evidence `grammar_inventory.rs` resolves: the
//!   rows graded `PASSTHROUGH` or `SUGARED` in full, every other row by name;
//! - `examples/*.vlt`, the CI-checked corpus: each example a working row cites
//!   first, once, with its `--` line comments dropped (they narrate history,
//!   and they are most of the bytes) and its `---` doc comments kept;
//! - `voltaic_diag::Code::all`, the diagnostic codes.
//!
//! It is committed as `crates/voltaic-mcp/reference.md` and embedded with
//! `include_str!`, because an installed binary has no repository to read. A
//! stale copy fails here; regenerate it like a golden:
//!
//! ```text
//! VOLTAIC_UPDATE=1 cargo test -p voltaic-mcp --test reference
//! ```

use std::path::{Path, PathBuf};

/// The size budget, in tokens, decided on #38: at most 25k.
const TOKEN_BUDGET: usize = 25_000;

/// A token is counted as four bytes, the usual estimate for English and code.
const BYTES_PER_TOKEN: usize = 4;

fn workspace_root() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("../..")
    .canonicalize()
    .expect("the workspace root should exist")
}

fn reference_path() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("reference.md")
}

/// One `| a | b | c |` table row, split into its trimmed cells.
///
/// A `\|` inside a cell is an escaped bar, not a separator.
fn cells(line: &str) -> Vec<String> {
  let inner = line.trim().trim_start_matches('|').trim_end_matches('|');
  let mut out = Vec::new();
  let mut cell = String::new();
  let mut chars = inner.chars().peekable();
  while let Some(c) = chars.next() {
    if c == '\\' && chars.peek() == Some(&'|') {
      cell.push('\\');
      cell.push('|');
      chars.next();
    } else if c == '|' {
      out.push(cell.trim().to_string());
      cell.clear();
    } else {
      cell.push(c);
    }
  }
  out.push(cell.trim().to_string());
  out
}

/// The first `examples/….vlt` path a cell cites, if any.
fn first_example(cell: &str) -> Option<String> {
  let start = cell.find("examples/")?;
  let rest = &cell[start..];
  let end = rest.find(".vlt")? + ".vlt".len();
  let path = &rest[..end];
  path
    .chars()
    .all(|c| c.is_ascii_alphanumeric() || matches!(c, '_' | '/' | '.' | '-'))
    .then(|| path.to_string())
}

/// An example with its `--` line comments dropped and blank runs collapsed.
///
/// A line inside a `"""` string is content, never a comment, so it is kept.
fn stripped(source: &str) -> String {
  let mut out = String::new();
  let mut in_multiline = false;
  let mut blank = true;
  for line in source.lines() {
    let trimmed = line.trim_start();
    let comment = trimmed.starts_with("--") && !trimmed.starts_with("---");
    if !in_multiline && comment {
      continue;
    }
    if line.trim().is_empty() {
      if !blank {
        out.push('\n');
      }
      blank = true;
    } else {
      out.push_str(line);
      out.push('\n');
      blank = false;
    }
    if line.matches("\"\"\"").count() % 2 == 1 {
      in_multiline = !in_multiline;
    }
  }
  out.trim_end().to_string()
}

/// `TabIndent` → `tab indent`.
fn words(name: &str) -> String {
  let mut out = String::new();
  for (i, c) in name.chars().enumerate() {
    if c.is_ascii_uppercase() {
      if i > 0 {
        out.push(' ');
      }
      out.push(c.to_ascii_lowercase());
    } else {
      out.push(c);
    }
  }
  out
}

fn render(root: &Path) -> String {
  let grammar =
    std::fs::read_to_string(root.join("docs/GRAMMAR.md")).expect("docs/GRAMMAR.md should read");

  let mut working = String::new();
  let mut absent = Vec::new();
  let mut examples: Vec<String> = Vec::new();
  let mut in_rust_section = false;
  for line in grammar.lines() {
    if line.starts_with("## ") {
      in_rust_section = line.starts_with("## 1.");
      continue;
    }
    if !in_rust_section {
      continue;
    }
    if let Some(heading) = line.strip_prefix("### ") {
      working.push_str(&format!(
        "\n### {heading}\n\n| Construct | Grade | Evidence and note |\n|---|---|---|\n"
      ));
      continue;
    }
    if !line.starts_with("| ") {
      continue;
    }
    let row = cells(line);
    if row.len() < 3 || row[0] == "Area" || row[0].starts_with("---") {
      continue;
    }
    let grade = row[1].trim_matches('`');
    if grade == "PASSTHROUGH" || grade == "SUGARED" {
      working.push_str(line);
      working.push('\n');
      if let Some(example) = first_example(&row[2])
        && !examples.contains(&example)
      {
        examples.push(example);
      }
    } else {
      absent.push(format!("- {} (`{grade}`)", row[0]));
    }
  }

  let mut out = String::new();
  out.push_str("# Voltaic language reference\n\n");
  out.push_str(
    "Generated by `crates/voltaic-mcp/tests/reference.rs` from `docs/GRAMMAR.md` §1, \
     `examples/` and the diagnostic code table; do not edit it by hand. Regenerate with \
     `VOLTAIC_UPDATE=1 cargo test -p voltaic-mcp --test reference`.\n\n",
  );
  out.push_str(
    "Voltaic is written in `.vlt` files and transpiles to ordinary Rust (`.vrs`). Layout is \
     significant. rustc checks every type and borrow; Voltaic reports rustc's errors against \
     the `.vlt`. A grade of `PASSTHROUGH` means the Rust construct is written unchanged; \
     `SUGARED` means it is reached through a different spelling, given in the note.\n",
  );
  out.push_str("\n## 1. Constructs that work\n");
  out.push_str(&working);
  out.push_str("\n## 2. Constructs a program cannot write\n\n");
  out.push_str(&absent.join("\n"));
  out.push_str("\n\n## 3. Examples\n\nOne program per construct, as cited by §1 first.\n");
  for example in &examples {
    let source = std::fs::read_to_string(root.join(example))
      .unwrap_or_else(|e| panic!("{example} is cited by docs/GRAMMAR.md and should read: {e}"));
    out.push_str(&format!(
      "\n### `{example}`\n\n```voltaic\n{}\n```\n",
      stripped(&source)
    ));
  }
  out.push_str("\n## 4. Diagnostic codes\n\n| Code | Meaning |\n|---|---|\n");
  for code in voltaic_diag::Code::all() {
    out.push_str(&format!(
      "| `{}` | {} |\n",
      code.text(),
      words(&format!("{code:?}"))
    ));
  }
  out
}

/// The committed reference is what the sources generate today.
#[test]
fn the_reference_is_current() {
  let rendered = render(&workspace_root());
  let path = reference_path();

  if std::env::var("VOLTAIC_UPDATE").is_ok() {
    std::fs::write(&path, &rendered).expect("should write reference.md");
    panic!(
      "updated crates/voltaic-mcp/reference.md. The rewrite is deliberate and this failure is \
       too: review the diff, then rebuild so the embedded copy follows."
    );
  }

  let found = std::fs::read_to_string(&path).unwrap_or_default();
  assert_eq!(
    rendered, found,
    "crates/voltaic-mcp/reference.md is stale: docs/GRAMMAR.md, examples/ or the code table \
     changed. VOLTAIC_UPDATE=1 cargo test -p voltaic-mcp --test reference"
  );
}

/// The tool serves the committed file, not some older copy.
#[test]
fn the_tool_returns_the_committed_reference() {
  let found = std::fs::read_to_string(reference_path()).expect("reference.md should read");
  let response = voltaic_mcp::reference().expect("the reference needs no environment");
  assert_eq!(response.reference, found);
  assert_eq!(voltaic_mcp::REFERENCE, found);
}

/// One call has to fit an assistant's context: at most 25k tokens.
#[test]
fn the_reference_fits_its_budget() {
  let size = voltaic_mcp::REFERENCE.len();
  assert!(
    size <= TOKEN_BUDGET * BYTES_PER_TOKEN,
    "the reference is {size} bytes, about {} tokens, over the {TOKEN_BUDGET}-token budget",
    size / BYTES_PER_TOKEN
  );
}

/// Every diagnostic code appears, so an assistant can look any one up.
#[test]
fn every_diagnostic_code_is_listed() {
  for code in voltaic_diag::Code::all() {
    assert!(
      voltaic_mcp::REFERENCE.contains(&format!("| `{}` |", code.text())),
      "{} is missing from the reference",
      code.text()
    );
  }
}
