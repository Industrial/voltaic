//! The prose of the literate sources, held to doc 137 §4
//! (Industrial/voltaic#488, the owner's ruling of 2026-12-22).
//!
//! A `.vlt.md` explains what its code does and how the pieces fit. The reasoning
//! behind a design stays in `docs/`, where it is dated and corrected, and the
//! prose links to the section instead of restating it. Three checks follow:
//!
//! - **Every link resolves.** A relative link names a file that exists, and a
//!   `#fragment` on a Markdown target names a heading in it. A link is the only
//!   part of prose that can be checked, so it is.
//! - **The compiler's own pages and the examples open with a heading and an
//!   introduction**, and hold no placeholder. `tools/literate/convert.sh` leaves
//!   [`PLACEHOLDER`] where a file had no comment to turn into prose; a crate's
//!   conversion is committed with the prose written.
//! - **A crate's sidecars follow their sources**: a `foo.vlt.md` is published by
//!   `foo.vlt.md.sig`, and a `foo.vlt.sig` left beside it is a stale answer.
//!
//! `no_comments.rs` is the other half: no `--` line inside a code block.

mod support;

use std::path::{Path, PathBuf};

/// The marker `tools/literate/convert.sh` writes where prose is owed.
const PLACEHOLDER: &str = "TODO(prose)";

fn root() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("../..")
    .canonicalize()
    .expect("the workspace root exists")
}

fn literate_under(dir: &Path, into: &mut Vec<PathBuf>) {
  let Ok(entries) = std::fs::read_dir(dir) else {
    return;
  };
  for entry in entries.flatten() {
    let path = entry.path();
    let name = entry.file_name().to_string_lossy().to_string();
    if path.is_dir() {
      if name.starts_with('.') || name == "target" || name == "node_modules" {
        continue;
      }
      literate_under(&path, into);
    } else if support::is_literate(&path) {
      into.push(path);
    }
  }
}

/// Every literate source in the repository, sorted.
fn pages() -> Vec<PathBuf> {
  let mut found = Vec::new();
  literate_under(&root(), &mut found);
  found.sort();
  found
}

/// The pages held to the full standard: the compiler's own source and the
/// examples. A fixture's page says what the fixture is for and nothing more is
/// asked of it.
fn held(path: &Path) -> bool {
  let root = root();
  let Ok(rel) = path.strip_prefix(&root) else {
    return false;
  };
  if rel.starts_with("examples") {
    return true;
  }
  support::ported()
    .iter()
    .any(|(name, _)| rel.starts_with(Path::new("crates").join(name).join("vlt")))
}

/// The prose lines of a page, numbered from 1: everything outside a counted
/// `voltaic` block.
fn prose_lines(text: &str) -> Vec<(usize, &str)> {
  let lines: Vec<&str> = text.split('\n').collect();
  let mut code = vec![false; lines.len()];
  for (start, end) in voltaic_driver::code_blocks(text) {
    for flag in code.iter_mut().take(end).skip(start) {
      *flag = true;
    }
  }
  lines
    .into_iter()
    .enumerate()
    .filter(|(n, _)| !code[*n])
    .map(|(n, line)| (n + 1, line))
    .collect()
}

/// A line with its inline code spans blanked, so a `](` inside backticks is not
/// read as a link.
fn without_code_spans(line: &str) -> String {
  let mut out = String::with_capacity(line.len());
  let mut inside = false;
  for c in line.chars() {
    if c == '`' {
      inside = !inside;
      out.push(' ');
    } else if inside {
      out.push(' ');
    } else {
      out.push(c);
    }
  }
  out
}

/// The targets of the inline links on a line: the text between `](` and its `)`.
fn link_targets(line: &str) -> Vec<String> {
  let line = without_code_spans(line);
  let mut found = Vec::new();
  let mut rest = line.as_str();
  while let Some(at) = rest.find("](") {
    rest = &rest[at + 2..];
    let target = if let Some(angled) = rest.strip_prefix('<') {
      angled.split('>').next().unwrap_or("")
    } else {
      rest
        .split(')')
        .next()
        .unwrap_or("")
        .split_whitespace()
        .next()
        .unwrap_or("")
    };
    found.push(target.replace("%20", " "));
  }
  found
}

/// GitHub's anchor for a heading: lowercased, punctuation dropped, spaces to
/// hyphens.
fn slug(heading: &str) -> String {
  heading
    .trim()
    .to_lowercase()
    .chars()
    .filter(|c| c.is_alphanumeric() || *c == ' ' || *c == '-' || *c == '_')
    .map(|c| if c == ' ' { '-' } else { c })
    .collect()
}

/// Every anchor a Markdown file offers, a repeated heading taking `-1`, `-2`.
fn anchors(text: &str) -> Vec<String> {
  let mut found: Vec<String> = Vec::new();
  let mut fenced = false;
  for line in text.lines() {
    if line.trim_start().starts_with("```") || line.trim_start().starts_with("~~~") {
      fenced = !fenced;
      continue;
    }
    if fenced || !line.starts_with('#') {
      continue;
    }
    let base = slug(line.trim_start_matches('#'));
    let repeats = found
      .iter()
      .filter(|a| {
        **a == base
          || a
            .strip_prefix(&format!("{base}-"))
            .is_some_and(|n| n.parse::<u32>().is_ok())
      })
      .count();
    if repeats == 0 {
      found.push(base);
    } else {
      found.push(format!("{base}-{repeats}"));
    }
  }
  found
}

/// Why a link does not resolve, or `None` when it does or is not ours to check.
fn broken(page: &Path, target: &str) -> Option<String> {
  if target.is_empty() {
    return Some("an empty link".to_string());
  }
  if target.contains("://") || target.starts_with("mailto:") {
    return None;
  }
  let (file, fragment) = match target.split_once('#') {
    Some((file, fragment)) => (file, Some(fragment)),
    None => (target, None),
  };
  let resolved = if file.is_empty() {
    page.to_path_buf()
  } else {
    page.parent().expect("a page has a directory").join(file)
  };
  if !resolved.exists() {
    return Some(format!("`{target}` names no file"));
  }
  let fragment = fragment?;
  if resolved.extension().is_none_or(|x| x != "md") {
    return None;
  }
  let text = std::fs::read_to_string(&resolved).ok()?;
  if anchors(&text).iter().any(|a| a == fragment) {
    None
  } else {
    Some(format!(
      "`{target}` names no heading in {}",
      resolved.file_name().unwrap_or_default().to_string_lossy()
    ))
  }
}

#[test]
fn every_link_in_the_prose_resolves() {
  let root = root();
  let mut offenders = Vec::new();
  let mut links = 0usize;
  for page in pages() {
    let text = std::fs::read_to_string(&page).expect("a listed page should be readable");
    for (n, line) in prose_lines(&text) {
      for target in link_targets(line) {
        links += 1;
        if let Some(why) = broken(&page, &target) {
          offenders.push(format!(
            "  {}:{n}: {why}",
            page.strip_prefix(&root).unwrap_or(&page).display()
          ));
        }
      }
    }
  }
  assert!(
    links > 0,
    "no literate page links anywhere, so this check reads nothing"
  );
  assert!(
    offenders.is_empty(),
    "doc 137 §4: prose links to `docs/` for the reasoning, and a link that does not \
     resolve is a citation nobody can follow:\n{}",
    offenders.join("\n")
  );
}

#[test]
fn every_held_page_opens_with_a_heading_and_an_introduction() {
  let root = root();
  let mut offenders = Vec::new();
  let mut seen = 0usize;
  for page in pages().into_iter().filter(|p| held(p)) {
    seen += 1;
    let shown = page
      .strip_prefix(&root)
      .unwrap_or(&page)
      .display()
      .to_string();
    let text = std::fs::read_to_string(&page).expect("a listed page should be readable");
    if text.contains(PLACEHOLDER) {
      offenders.push(format!(
        "  {shown}: still holds the `{PLACEHOLDER}` placeholder"
      ));
      continue;
    }
    let first_block = voltaic_driver::code_blocks(&text)
      .first()
      .map_or(usize::MAX, |(start, _)| *start);
    let before: Vec<&str> = prose_lines(&text)
      .into_iter()
      .filter(|(n, line)| *n <= first_block && !line.trim().is_empty())
      .map(|(_, line)| line)
      .collect();
    if !before.first().is_some_and(|line| line.starts_with("# ")) {
      offenders.push(format!("  {shown}: does not open with a `# ` heading"));
    } else if !before
      .iter()
      .skip(1)
      .any(|line| !line.starts_with('#') && !line.starts_with("```") && !line.starts_with("~~~"))
    {
      offenders.push(format!(
        "  {shown}: has no introduction between its heading and its first block"
      ));
    }
  }
  assert!(seen > 0, "no literate page is held to the standard");
  assert!(
    offenders.is_empty(),
    "doc 137 §4: a page says what its code does before showing it:\n{}",
    offenders.join("\n")
  );
}

#[test]
fn no_literate_source_keeps_a_plain_sidecar_or_a_plain_twin() {
  let root = root();
  let mut offenders = Vec::new();
  for page in pages() {
    let shown = page
      .strip_prefix(&root)
      .unwrap_or(&page)
      .display()
      .to_string();
    // `voltaic new` embeds both programs of its template and writes one of
    // them; `new_project.rs` holds the pair to building the same Rust.
    if shown.starts_with("crates/voltaic-cli/template/") {
      continue;
    }
    let plain = support::beside(&page, "vlt");
    if plain.exists() {
      offenders.push(format!(
        "  {shown}: `{}` is still beside it",
        plain.display()
      ));
    }
    let stale = support::beside(&page, "vlt.sig");
    if stale.exists() {
      offenders.push(format!(
        "  {shown}: its sidecar is `<file>.vlt.md.sig`, and a `.vlt.sig` is still beside it"
      ));
    }
  }
  assert!(
    offenders.is_empty(),
    "a converted file leaves nothing of its plain form behind:\n{}",
    offenders.join("\n")
  );
}

#[test]
fn a_heading_slug_is_the_anchor_github_gives_it() {
  assert_eq!(
    slug(" 3. Which prose becomes which comment"),
    "3-which-prose-becomes-which-comment"
  );
  assert_eq!(
    slug(" `voltaic fmt` and editors"),
    "voltaic-fmt-and-editors"
  );
  assert_eq!(
    anchors("# A\n## Gates\n```\n# not a heading\n```\n## Gates\n"),
    vec!["a", "gates", "gates-1"]
  );
}

#[test]
fn a_link_target_is_read_with_or_without_angle_brackets() {
  assert_eq!(
    link_targets(
      "see [doc 110](<../docs/110 - 112 - Literate Source Files.md#8-gates>) and [b](c.md)"
    ),
    vec![
      "../docs/110 - 112 - Literate Source Files.md#8-gates",
      "c.md"
    ]
  );
  assert_eq!(link_targets("`[not](a link)`"), Vec::<String>::new());
  assert_eq!(link_targets("[spaced](a%20b.md)"), vec!["a b.md"]);
}
