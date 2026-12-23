//! The language reference `voltaic_reference` returns, generated and checked.
//!
//! Industrial/voltaic#38: an assistant that has never seen Voltaic learns it
//! over MCP. The reference is **generated**, never written by hand, from three
//! sources that are already gated elsewhere:
//!
//! - `docs/GRAMMAR.md` §1, whose evidence `grammar_inventory.rs` resolves: the
//!   rows graded `PASSTHROUGH` or `SUGARED` in full, every other row by name;
//! - `examples/*.vlt`, the CI-checked corpus: each example a working row cites
//!   first, once, with its `--` line comments dropped (they narrate history,
//!   and they are most of the bytes) and its `---` doc comments kept;
//! - `voltaic_diag::Code::all`, the diagnostic codes.
//!
//! #481: it is served **in sections**, because one file had reached its 25k-token
//! cap and every new GRAMMAR row pushed it over. Each `### 1.N` heading of
//! GRAMMAR.md §1 is one section, holding that heading's rows and the examples
//! they cite first; the diagnostic codes are one more; and an index names them
//! all. The budget applies to each section, which is what one tool call returns.
//!
//! The sections are committed under `crates/voltaic-mcp/reference/`, one
//! `<name>.md` each, and embedded with `include_str!` through `SECTIONS` in
//! `vlt/tools.vlt`, because an installed binary has no repository to read. A
//! stale copy fails here; regenerate them like goldens:
//!
//! ```text
//! VOLTAIC_UPDATE=1 cargo test -p voltaic-mcp --test reference
//! ```

use std::path::{Path, PathBuf};

/// The size budget, in tokens, decided on #38: at most 25k **per response**,
/// which since #481 is per section.
const TOKEN_BUDGET: usize = 25_000;

/// A token is counted as four bytes, the usual estimate for English and code.
const BYTES_PER_TOKEN: usize = 4;

fn workspace_root() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("../..")
    .canonicalize()
    .expect("the workspace root should exist")
}

fn reference_dir() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("reference")
}

/// The committed sections, by name, sorted.
fn committed() -> Vec<(String, String)> {
  let mut found = Vec::new();
  for entry in std::fs::read_dir(reference_dir()).into_iter().flatten() {
    let path = entry.expect("the reference directory should list").path();
    if path.extension().is_some_and(|e| e == "md") {
      let name = path
        .file_stem()
        .and_then(|s| s.to_str())
        .expect("a section file has a UTF-8 name")
        .to_string();
      let text = std::fs::read_to_string(&path).expect("a section should read");
      found.push((name, text));
    }
  }
  found.sort();
  found
}

/// `1.6 Statements and control flow` → `statements-and-control-flow`.
fn slug(heading: &str) -> String {
  let title = heading
    .split_once(' ')
    .map_or(heading, |(_, rest)| rest)
    .to_ascii_lowercase();
  let mut out = String::new();
  for c in title.chars() {
    if c.is_ascii_alphanumeric() {
      out.push(c);
    } else if !out.is_empty() && !out.ends_with('-') {
      out.push('-');
    }
  }
  out.trim_end_matches('-').to_string()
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
  let mut end = rest.find(".vlt")? + ".vlt".len();
  if rest[end..].starts_with(".md") {
    end += ".md".len();
  }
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

/// One `### 1.N` heading of `docs/GRAMMAR.md` §1, gathered.
#[derive(Default)]
struct Section {
  heading: String,
  name: String,
  working: String,
  constructs: Vec<String>,
  absent: Vec<String>,
  examples: Vec<String>,
  elsewhere: Vec<String>,
}

const GENERATED: &str = "Generated from `docs/GRAMMAR.md` §1, `examples/` and the diagnostic \
                         code table by `crates/voltaic-mcp/tests/reference.rs`; do not edit it \
                         by hand. Regenerate with `VOLTAIC_UPDATE=1 cargo test -p voltaic-mcp \
                         --test reference`.";

const GRADES: &str = "A grade of `PASSTHROUGH` means the Rust construct is written unchanged; \
                      `SUGARED` means it is reached through a different spelling, given in the \
                      note.";

fn sections(grammar: &str) -> Vec<Section> {
  let mut sections: Vec<Section> = Vec::new();
  let mut owners: Vec<(String, String)> = Vec::new();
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
      sections.push(Section {
        heading: heading.to_string(),
        name: slug(heading),
        ..Section::default()
      });
      continue;
    }
    if !line.starts_with("| ") {
      continue;
    }
    let Some(section) = sections.last_mut() else {
      continue;
    };
    let row = cells(line);
    if row.len() < 3 || row[0] == "Area" || row[0].starts_with("---") {
      continue;
    }
    let grade = row[1].trim_matches('`');
    if grade != "PASSTHROUGH" && grade != "SUGARED" {
      section.absent.push(format!("- {} (`{grade}`)", row[0]));
      continue;
    }
    section.working.push_str(line);
    section.working.push('\n');
    section.constructs.push(row[0].clone());
    let Some(example) = first_example(&row[2]) else {
      continue;
    };
    match owners.iter().find(|(cited, _)| *cited == example) {
      None => {
        owners.push((example.clone(), section.name.clone()));
        section.examples.push(example);
      }
      Some((_, owner)) if *owner != section.name => {
        let note = format!("`{example}` (section `{owner}`)");
        if !section.elsewhere.contains(&note) {
          section.elsewhere.push(note);
        }
      }
      Some(_) => {}
    }
  }
  sections
}

fn render_section(root: &Path, section: &Section) -> String {
  let mut out = format!(
    "# Voltaic reference: {}\n\nSection `{}` of the Voltaic language reference, `docs/GRAMMAR.md` \
     §{}. `voltaic_reference` with no `section` lists every section. {GENERATED}\n\n{GRADES}\n",
    section.heading, section.name, section.heading
  );
  out.push_str(
    "\n## Constructs that work\n\n| Construct | Grade | Evidence and note |\n|---|---|---|\n",
  );
  out.push_str(&section.working);
  if !section.absent.is_empty() {
    out.push_str("\n## Constructs a program cannot write\n\n");
    out.push_str(&section.absent.join("\n"));
    out.push('\n');
  }
  if !section.examples.is_empty() || !section.elsewhere.is_empty() {
    out.push_str("\n## Examples\n\nOne program per construct, as cited by the rows above first.\n");
  }
  for example in &section.examples {
    let text = std::fs::read_to_string(root.join(example))
      .unwrap_or_else(|e| panic!("{example} is cited by docs/GRAMMAR.md and should read: {e}"));
    let source = voltaic_driver::voltaic_text(&root.join(example), text);
    out.push_str(&format!(
      "\n### `{example}`\n\n```voltaic\n{}\n```\n",
      stripped(&source)
    ));
  }
  if !section.elsewhere.is_empty() {
    out.push_str(&format!(
      "\nAlso cited above, and shown in the section that cites it first: {}.\n",
      section.elsewhere.join(", ")
    ));
  }
  out
}

fn render_codes() -> String {
  let mut out = format!(
    "# Voltaic reference: diagnostic codes\n\nSection `diagnostic-codes` of the Voltaic language \
     reference: every code Voltaic reports, and what it means. {GENERATED}\n\n| Code | Meaning \
     |\n|---|---|\n"
  );
  for code in voltaic_diag::Code::all() {
    out.push_str(&format!(
      "| `{}` | {} |\n",
      code.text(),
      words(&format!("{code:?}"))
    ));
  }
  out
}

/// Every section, the index first and then in the order the index lists them.
fn render(root: &Path) -> Vec<(String, String)> {
  let grammar =
    std::fs::read_to_string(root.join("docs/GRAMMAR.md")).expect("docs/GRAMMAR.md should read");

  let mut parts = Vec::new();
  let mut rows = String::new();
  for section in sections(&grammar) {
    let text = render_section(root, &section);
    rows.push_str(&format!(
      "| `{}` | §{}: {} | ~{} |\n",
      section.name,
      section.heading,
      section.constructs.join("; "),
      text.len() / BYTES_PER_TOKEN
    ));
    parts.push((section.name, text));
  }
  let codes = render_codes();
  rows.push_str(&format!(
    "| `diagnostic-codes` | Every diagnostic code Voltaic reports, and what it means | ~{} |\n",
    codes.len() / BYTES_PER_TOKEN
  ));
  parts.push(("diagnostic-codes".to_string(), codes));

  let index = format!(
    "# Voltaic language reference\n\n{GENERATED}\n\nVoltaic is written in `.vlt` files and \
     transpiles to ordinary Rust (`.vrs`). Layout is significant. rustc checks every type and \
     borrow; Voltaic reports rustc's errors against the `.vlt`. {GRADES}\n\nThe reference is \
     served in sections, so that each answer fits one response. Call `voltaic_reference` with \
     `section` set to a name below for its working constructs, the constructs a program cannot \
     write, and one example program per construct. With no `section` it returns this \
     index.\n\n| Section | Covers | Tokens |\n|---|---|---|\n{rows}"
  );
  parts.insert(0, ("index".to_string(), index));
  parts
}

fn request(section: Option<&str>) -> voltaic_mcp::ReferenceRequest {
  voltaic_mcp::ReferenceRequest {
    section: section.map(str::to_string),
  }
}

/// The committed sections are what the sources generate today, and no others.
#[test]
fn the_reference_is_current() {
  let mut rendered = render(&workspace_root());
  rendered.sort();
  let dir = reference_dir();

  if std::env::var("VOLTAIC_UPDATE").is_ok() {
    for (name, _) in committed() {
      std::fs::remove_file(dir.join(format!("{name}.md"))).expect("should remove a stale section");
    }
    std::fs::create_dir_all(&dir).expect("should create the reference directory");
    for (name, text) in &rendered {
      std::fs::write(dir.join(format!("{name}.md")), text).expect("should write a section");
    }
    panic!(
      "updated crates/voltaic-mcp/reference/. The rewrite is deliberate and this failure is \
       too: review the diff, keep `SECTIONS` in vlt/tools.vlt naming every file, then rebuild so \
       the embedded copies follow."
    );
  }

  let found = committed();
  let names = |parts: &[(String, String)]| parts.iter().map(|p| p.0.clone()).collect::<Vec<_>>();
  assert_eq!(
    names(&rendered),
    names(&found),
    "crates/voltaic-mcp/reference/ holds other sections than docs/GRAMMAR.md's headings give. \
     VOLTAIC_UPDATE=1 cargo test -p voltaic-mcp --test reference"
  );
  for ((name, want), (_, have)) in rendered.iter().zip(&found) {
    assert_eq!(
      want, have,
      "crates/voltaic-mcp/reference/{name}.md is stale: docs/GRAMMAR.md, examples/ or the code \
       table changed. VOLTAIC_UPDATE=1 cargo test -p voltaic-mcp --test reference"
    );
  }
}

/// The tool serves every committed section by its name, and nothing it does not commit.
#[test]
fn the_tool_serves_every_committed_section() {
  let found = committed();
  let mut served: Vec<&str> = voltaic_mcp::SECTIONS.iter().map(|s| s.0).collect();
  served.sort_unstable();
  let names: Vec<&str> = found.iter().map(|s| s.0.as_str()).collect();
  assert_eq!(
    served, names,
    "`SECTIONS` in crates/voltaic-mcp/vlt/tools.vlt.md should name every file in reference/"
  );
  for (name, text) in &found {
    let response = voltaic_mcp::reference(&request(Some(name)))
      .unwrap_or_else(|e| panic!("section `{name}` should be served: {e}"));
    assert_eq!(&response.section, name);
    assert_eq!(
      &response.reference, text,
      "section `{name}` is not the committed file"
    );
  }
}

/// With no section the tool answers the index, which names every other section.
#[test]
fn no_section_is_the_index_and_it_names_every_section() {
  let response = voltaic_mcp::reference(&request(None)).expect("the index needs no environment");
  assert_eq!(response.section, "index");
  for (name, _) in voltaic_mcp::SECTIONS.iter().filter(|s| s.0 != "index") {
    assert!(
      response.reference.contains(&format!("| `{name}` |")),
      "the index should list section `{name}`"
    );
  }
}

/// An unknown section is refused, and the refusal names the ones that exist.
#[test]
fn an_unknown_section_is_refused_with_the_names() {
  let refused = voltaic_mcp::reference(&request(Some("no-such-section")))
    .expect_err("an unknown section should be refused");
  assert!(refused.contains("no-such-section"), "{refused}");
  for (name, _) in voltaic_mcp::SECTIONS {
    assert!(
      refused.contains(name),
      "the refusal should name `{name}`: {refused}"
    );
  }
}

/// One call has to fit an assistant's context: every section, at most 25k tokens.
#[test]
fn every_section_fits_its_budget() {
  for (name, text) in voltaic_mcp::SECTIONS {
    let size = text.len();
    assert!(
      size <= TOKEN_BUDGET * BYTES_PER_TOKEN,
      "section `{name}` is {size} bytes, about {} tokens, over the {TOKEN_BUDGET}-token budget. \
       Split its heading in docs/GRAMMAR.md",
      size / BYTES_PER_TOKEN
    );
  }
}

/// Every diagnostic code appears, so an assistant can look any one up.
#[test]
fn every_diagnostic_code_is_listed() {
  let codes = voltaic_mcp::reference(&request(Some("diagnostic-codes")))
    .expect("the codes are a section")
    .reference;
  for code in voltaic_diag::Code::all() {
    assert!(
      codes.contains(&format!("| `{}` |", code.text())),
      "{} is missing from the reference",
      code.text()
    );
  }
}
