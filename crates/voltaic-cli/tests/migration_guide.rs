//! `docs/MIGRATION.md`'s Voltaic 2 → 3 guide, held to the migrator
//! (Industrial/voltaic#294).
//!
//! The guide tells a reader what `voltaic migrate` does to their source, so
//! every example in it has to be something the migrator is tested on. AGENTS.md
//! states the rule for fixtures: a `.vlt` is a file, and nothing embeds language
//! source where no gate reads it. The book's pages obey it through `book.rs`;
//! this is the same rule for the guide.
//!
//! - A fenced `voltaic` block is a lone `{{#include …}}` of a fixture under
//!   `crates/voltaic-cli/tests/migrate/`, and `migrate.rs` or `members.rs` names
//!   that file, so the binary is run over it and the result compared.
//! - The 2 → 3 sections (§3.11, §6.1 and §6.2) hold no other kind of code block
//!   than `bash`, so no example there can be inline source.
//! - Every `#289` wave and every `#321` ticket has a row in §3.11's table, and
//!   each row says what rewrites it.
//! - Every flag `voltaic migrate` reads is named in the guide, and every flag
//!   the guide names is one some command reads.
//! - Every repository path the guide cites exists.
//!
//! `docs/MIGRATION.md` is not an mdBook chapter, so nothing expands the
//! directive: a reader on the forge sees the path, and the path is the point.
//! The guide's 1 → 2 sections (§6.3 to §6.6) predate this and keep their inline
//! blocks, which carry no info string and are therefore not `voltaic` blocks.

use std::collections::BTreeSet;
use std::path::{Path, PathBuf};

/// A wave of Industrial/voltaic#289, as the table's first cell spells it.
const WAVES: [&str; 6] = ["wave 3", "wave 4", "wave 6", "wave 7", "wave 8", "wave 9"];

/// The surface tickets of Industrial/voltaic#321 that the ticket lists.
const TICKETS: [&str; 8] = [
  "#313", "#314", "#315", "#316", "#317", "#318", "#319", "#320",
];

/// Flags the guide names that belong to a command other than `migrate`.
const OTHER_COMMANDS: [&str; 6] = [
  "--version",
  "--why",
  "--semver",
  "--require-signatures",
  "--no-refine",
  "--root",
];

fn root() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("../..")
}

fn read(relative: &str) -> String {
  let path = root().join(relative);
  std::fs::read_to_string(&path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

fn guide() -> String {
  read("docs/MIGRATION.md")
}

struct Block {
  line: usize,
  heading: String,
  info: String,
  body: Vec<String>,
}

/// Every fenced block, with the nearest `##` or `###` heading above it.
fn blocks(text: &str) -> Vec<Block> {
  let mut out = Vec::new();
  let mut open: Option<Block> = None;
  let mut heading = String::new();
  for (index, line) in text.lines().enumerate() {
    if let Some(info) = line.strip_prefix("```") {
      match open.take() {
        Some(done) => out.push(done),
        None => {
          open = Some(Block {
            line: index + 1,
            heading: heading.clone(),
            info: info.trim().to_string(),
            body: Vec::new(),
          })
        }
      }
    } else if let Some(block) = open.as_mut() {
      block.body.push(line.to_string());
    } else if line.starts_with("## ") || line.starts_with("### ") {
      heading = line.trim_start_matches('#').trim().to_string();
    }
  }
  out
}

/// The text outside every fenced block, where prose and tables live.
fn prose(text: &str) -> String {
  let mut out = String::new();
  let mut fenced = false;
  for line in text.lines() {
    if line.starts_with("```") {
      fenced = !fenced;
    } else if !fenced {
      out.push_str(line);
      out.push('\n');
    }
  }
  out
}

/// The body of the section whose heading starts with `heading`, up to the next
/// heading at the same depth or shallower.
fn section(text: &str, heading: &str) -> String {
  let depth = heading.chars().take_while(|c| *c == '#').count();
  let mut out = String::new();
  let mut inside = false;
  let mut fenced = false;
  for line in text.lines() {
    if line.starts_with("```") {
      fenced = !fenced;
    }
    let hashes = line.chars().take_while(|c| *c == '#').count();
    let is_heading = !fenced && hashes > 0 && line[hashes..].starts_with(' ');
    if inside && is_heading && hashes <= depth {
      break;
    }
    if !inside && line.starts_with(heading) {
      inside = true;
    }
    if inside {
      out.push_str(line);
      out.push('\n');
    }
  }
  assert!(
    !out.is_empty(),
    "docs/MIGRATION.md has no section `{heading}`"
  );
  out
}

fn two_to_three(text: &str) -> String {
  section(text, "### 3.11 ")
}

/// The file a lone `{{#include …}}` names, or `None` if the body is anything else.
fn include_target(body: &[String]) -> Option<String> {
  let lines: Vec<&String> = body.iter().filter(|l| !l.trim().is_empty()).collect();
  let [line] = lines.as_slice() else {
    return None;
  };
  let inner = line
    .trim()
    .strip_prefix("{{#include ")?
    .strip_suffix("}}")?;
  Some(inner.trim().to_string())
}

/// The spans between backticks, with a span that wraps a line joined by one space.
fn spans(text: &str) -> Vec<String> {
  text
    .split('`')
    .skip(1)
    .step_by(2)
    .map(|span| span.split_whitespace().collect::<Vec<_>>().join(" "))
    .collect()
}

/// The rows of the table under `#### The table`, each as its cells.
fn table_rows(text: &str) -> Vec<Vec<String>> {
  let masked = section(&two_to_three(text), "#### The table").replace("\\|", "\u{0}");
  masked
    .lines()
    .filter(|line| line.starts_with('|') && !line.starts_with("|---"))
    .skip(1)
    .map(|line| {
      line
        .trim()
        .trim_matches('|')
        .split('|')
        .map(|cell| cell.trim().replace('\u{0}', "|"))
        .collect()
    })
    .collect()
}

/// The flags `voltaic migrate` reads, from its own argument parser.
fn migrate_flags() -> BTreeSet<String> {
  let source = read("crates/voltaic-cli/vlt/migrate_command.vlt.md");
  let found: BTreeSet<String> = source
    .lines()
    .filter_map(|line| {
      let line = line.trim();
      line
        .strip_prefix("| arg.as_str () is \"--")
        .or_else(|| line.strip_prefix("| arg.as_str! is \"--"))
    })
    .filter_map(|rest| rest.split('"').next())
    .map(|name| format!("--{name}"))
    .collect();
  assert!(
    found.len() >= 10,
    "the argument parser in migrate_command.vlt changed shape: only {found:?} were read"
  );
  found
}

fn flags_named(text: &str) -> BTreeSet<String> {
  let mut found = BTreeSet::new();
  let mut rest = text;
  while let Some(at) = rest.find("--") {
    let tail = &rest[at..];
    let end = tail
      .char_indices()
      .find(|(_, c)| !(c.is_ascii_lowercase() || *c == '-'))
      .map_or(tail.len(), |(i, _)| i);
    let boundary = at == 0 || !rest[..at].ends_with(|c: char| c.is_ascii_alphanumeric());
    if end > 2 && boundary {
      found.insert(tail[..end].trim_end_matches('-').to_string());
    }
    rest = &tail[end.max(2)..];
  }
  found.retain(|flag| flag.len() > 2);
  found
}

#[test]
fn every_voltaic_block_is_a_lone_include_of_a_fixture_the_migrate_suite_runs() {
  let text = guide();
  let gates = format!(
    "{}{}",
    read("crates/voltaic-cli/tests/migrate.rs"),
    read("crates/voltaic-cli/tests/members.rs")
  );
  let mut seen = 0;
  for block in blocks(&text).iter().filter(|b| b.info == "voltaic") {
    let target = include_target(&block.body).unwrap_or_else(|| {
      panic!(
        "docs/MIGRATION.md:{}: a `voltaic` block must be one `{{{{#include …}}}}` line and nothing else",
        block.line
      )
    });
    let inside = target
      .strip_prefix("../crates/voltaic-cli/tests/migrate/")
      .unwrap_or_else(|| {
        panic!(
          "docs/MIGRATION.md:{}: `{target}` is not a fixture under crates/voltaic-cli/tests/migrate/",
          block.line
        )
      });
    assert!(
      root().join("docs").join(&target).is_file(),
      "docs/MIGRATION.md:{}: `{target}` does not exist",
      block.line
    );
    assert!(
      gates.contains(&format!("\"{inside}\"")),
      "docs/MIGRATION.md:{}: neither migrate.rs nor members.rs names `{inside}`, so nothing runs the migrator over it",
      block.line
    );
    seen += 1;
  }
  assert!(seen >= 20, "the guide lost its examples: {seen} includes");
}

#[test]
fn the_two_to_three_sections_hold_no_inline_source() {
  let text = guide();
  let mut seen = 0;
  for block in blocks(&text) {
    let ours = block.heading.starts_with("3.11 ")
      || block.heading.starts_with("6.1 ")
      || block.heading.starts_with("6.2 ");
    if !ours {
      continue;
    }
    seen += 1;
    assert!(
      block.info == "voltaic" || block.info == "bash",
      "docs/MIGRATION.md:{}: a block tagged `{}` under `{}`: an example here is a `voltaic` include, and a command is `bash`",
      block.line,
      block.info,
      block.heading
    );
  }
  assert!(seen > 0, "no block was found under §3.11, §6.1 or §6.2");
}

#[test]
fn every_wave_and_every_ticket_has_a_row_that_names_what_rewrites_it() {
  let rows = table_rows(&guide());
  for row in &rows {
    assert_eq!(
      row.len(),
      4,
      "a row of §3.11's table is not four cells: {row:?}"
    );
    assert!(
      row.iter().all(|cell| !cell.is_empty()),
      "a row of §3.11's table has an empty cell: {row:?}"
    );
  }
  let firsts: Vec<&str> = rows.iter().map(|row| row[0].as_str()).collect();
  for wanted in WAVES.iter().chain(TICKETS.iter()) {
    assert!(
      firsts.iter().any(|cell| cell.contains(wanted)),
      "§3.11's table has no row for {wanted}"
    );
  }
}

#[test]
fn every_fixture_the_table_names_exists() {
  let directory = root().join("crates/voltaic-cli/tests/migrate");
  let mut seen = 0;
  for row in table_rows(&guide()) {
    for name in spans(&row[3]).iter().filter(|s| s.ends_with(".vlt")) {
      assert!(
        directory.join(name).is_file(),
        "§3.11's table names `{name}`, which is not under crates/voltaic-cli/tests/migrate/"
      );
      seen += 1;
    }
  }
  assert!(seen >= 10, "the table names only {seen} fixtures");
}

#[test]
fn every_migrate_flag_is_named_and_every_named_flag_is_read() {
  let text = guide();
  let read_by_migrate = migrate_flags();
  let named = flags_named(&text);
  for flag in &read_by_migrate {
    assert!(
      named.contains(flag),
      "`voltaic migrate` reads `{flag}`, and docs/MIGRATION.md never names it"
    );
  }
  for flag in &named {
    assert!(
      read_by_migrate.contains(flag) || OTHER_COMMANDS.contains(&flag.as_str()),
      "docs/MIGRATION.md names `{flag}`, which `voltaic migrate` does not read"
    );
  }
}

#[test]
fn every_path_the_guide_cites_exists() {
  let text = prose(&guide());
  let mut seen = 0;
  for span in spans(&text) {
    let rooted = ["crates/", "examples/", "docs/", "tests/", "seed/"]
      .iter()
      .any(|prefix| span.starts_with(prefix));
    let named = [".vlt", ".rs", ".md", ".vrs", ".stdout"]
      .iter()
      .any(|suffix| span.ends_with(suffix));
    if !rooted || !named || span.contains('<') || span.contains('*') {
      continue;
    }
    assert!(
      root().join(&span).exists(),
      "docs/MIGRATION.md cites `{span}`, which does not exist"
    );
    seen += 1;
  }
  assert!(seen >= 10, "only {seen} cited paths were found");
}

#[test]
fn nothing_that_has_landed_is_still_announced() {
  let text = guide();
  for phrase in ["Coming in Voltaic 3", "Still ahead"] {
    assert!(
      !text.contains(phrase),
      "docs/MIGRATION.md still says `{phrase}`: 3.0.0 has shipped what it announced"
    );
  }
}

/// The Voltaic 4 surface and keyword tickets of Industrial/voltaic#503, each of
/// which §3.12 gives a subsection (#542).
const FOUR_TICKETS: [&str; 22] = [
  "#506", "#507", "#508", "#509", "#510", "#511", "#512", "#513", "#514", "#515", "#516", "#518",
  "#519", "#520", "#521", "#522", "#523", "#524", "#525", "#526", "#527", "#528",
];

/// The names of the 4.0 rewrites a user runs, read from their registry pages:
/// every `name: "…"` under `crates/voltaic-driver/vlt/migrate4/`, less the two
/// the migrator runs on its own behalf.
fn four_rewrites() -> BTreeSet<String> {
  let dir = root().join("crates/voltaic-driver/vlt/migrate4");
  let mut found = BTreeSet::new();
  for entry in std::fs::read_dir(&dir).expect("the migrate4 registry pages") {
    let path = entry.expect("a directory entry").path();
    if !path.to_string_lossy().ends_with(".vlt.md") {
      continue;
    }
    let text = std::fs::read_to_string(&path).expect("a registry page");
    for line in text.lines() {
      if let Some(rest) = line.trim().strip_prefix("name: \"")
        && let Some(name) = rest
          .split('"')
          .next()
          .filter(|name| name.chars().all(|c| c.is_ascii_lowercase() || c == '_'))
      {
        found.insert(name.to_string());
      }
    }
  }
  found.remove("probe_rename");
  found.remove("inner_shadow_rename");
  assert!(
    found.len() >= 20,
    "the migrate4 registry pages changed shape: only {found:?} were read"
  );
  found
}

#[test]
fn every_four_rewrite_is_named_and_every_named_one_is_registered() {
  let text = section(&guide(), "### 3.12 ");
  let registered = four_rewrites();
  let named: BTreeSet<String> = spans(&prose(&text))
    .into_iter()
    .filter_map(|span| span.strip_prefix("migrate4/").map(str::to_string))
    .filter(|name| !name.contains('<'))
    .collect();
  for name in &registered {
    assert!(
      named.contains(name),
      "the 4.0 rewrite `{name}` is registered, and §3.12 never names `migrate4/{name}`"
    );
  }
  for name in &named {
    assert!(
      registered.contains(name),
      "§3.12 names `migrate4/{name}`, which no registry page under crates/voltaic-driver/vlt/migrate4/ declares"
    );
  }
}

#[test]
fn every_four_ticket_has_a_subsection() {
  let text = section(&guide(), "### 3.12 ");
  let headings: Vec<&str> = text.lines().filter(|l| l.starts_with("#### ")).collect();
  for ticket in FOUR_TICKETS {
    assert!(
      headings.iter().any(|h| h.contains(&format!("({ticket}"))),
      "§3.12 has no subsection for {ticket}"
    );
  }
}
