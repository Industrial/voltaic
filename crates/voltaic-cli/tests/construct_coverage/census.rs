use std::fmt::Write as _;
use std::path::{Path, PathBuf};

use crate::WITNESSES;
use crate::corpus::Source;

struct Corpus {
  name: &'static str,
  files: Vec<Source>,
  total: usize,
}

fn collect(dir: &Path, into: &mut Vec<PathBuf>) {
  let Ok(entries) = std::fs::read_dir(dir) else {
    return;
  };
  for entry in entries.flatten() {
    let path = entry.path();
    let name = entry.file_name().to_string_lossy().into_owned();
    if path.is_dir() {
      if name != "target" && name != ".git" && name != "node_modules" {
        collect(&path, into);
      }
    } else if crate::support::is_source(&path) {
      into.push(path);
    }
  }
}

fn load(name: &'static str, mut paths: Vec<PathBuf>) -> Corpus {
  paths.sort();
  let total = paths.len();
  let files = paths
    .into_iter()
    .filter_map(|path| {
      let text = std::fs::read_to_string(&path).ok()?;
      let text = voltaic_driver::voltaic_text(&path, text);
      Source::new(path.to_string_lossy().into_owned(), text)
    })
    .collect();
  Corpus { name, files, total }
}

fn compiler_paths() -> Vec<PathBuf> {
  let root = crate::workspace_root();
  let generation = std::fs::read_to_string(root.join("seed/GENERATION")).unwrap_or_default();
  let mut found = Vec::new();
  for line in generation.lines() {
    let line = line.split('#').next().unwrap_or_default().trim();
    if let Some(name) = line.split_whitespace().next() {
      collect(&root.join("crates").join(name).join("vlt"), &mut found);
    }
  }
  found
}

fn dotfiles_paths() -> Option<Vec<PathBuf>> {
  let dir = std::env::var_os("VOLTAIC_CENSUS_DOTFILES")
    .map(PathBuf::from)
    .or_else(|| std::env::var_os("HOME").map(|h| PathBuf::from(h).join(".dotfiles/rust/tools")))?;
  if !dir.is_dir() {
    return None;
  }
  let mut found = Vec::new();
  collect(&dir, &mut found);
  (!found.is_empty()).then_some(found)
}

fn files_using(corpus: &Corpus, witness: &crate::corpus::Witness) -> usize {
  corpus
    .files
    .iter()
    .filter(|file| witness.unmet(std::slice::from_ref(*file)).is_none())
    .count()
}

fn report(corpora: &[Corpus]) -> String {
  let mut out = String::new();
  out.push_str("# Construct census\n\n");
  out.push_str(
    "**Generated** by `crates/voltaic-cli/tests/construct_coverage/census.rs`. A measurement,\n\
     not a gate: nothing here is asserted, and the budget it informs is enforced later.\n\n",
  );
  out.push_str("```bash\nVOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test construct_coverage census -- --nocapture\n```\n\n");
  out.push_str(
    "A **construct** is a reachable row of `docs/GRAMMAR.md` (`SUGARED` or `PASSTHROUGH`), and\n\
     its **witness** is the one `construct_coverage.rs` already uses to demand an example: a\n\
     pattern over the lexer's tokens, or a shape predicate. A cell is the **number of source files**\n\
     in the corpus where the witness holds, not the number of occurrences. The third corpus is the\n\
     nixos-dotfiles Voltaic tools (`~/.dotfiles/rust/tools`, read only); it is absent where that\n\
     directory is, and its column then reads `n/a`. Files that fail to lex are counted in the\n\
     corpus size and not in any cell.\n\n",
  );
  out.push_str("| Corpus | Source files | Lexed |\n|---|---:|---:|\n");
  for c in corpora {
    let _ = writeln!(out, "| {} | {} | {} |", c.name, c.total, c.files.len());
  }
  out.push_str("\n| Construct |");
  for c in corpora {
    let _ = write!(out, " {} |", c.name);
  }
  out.push_str("\n|---|");
  for _ in corpora {
    out.push_str("---:|");
  }
  out.push('\n');
  for covers in WITNESSES {
    let _ = write!(out, "| {} |", covers.row.replace('|', "\\|"));
    for c in corpora {
      if c.total == 0 {
        out.push_str(" n/a |");
      } else {
        let _ = write!(out, " {} |", files_using(c, &covers.witness));
      }
    }
    out.push('\n');
  }
  out
}

#[test]
fn census() {
  let root = crate::workspace_root();
  let mut examples = Vec::new();
  collect(&root.join("examples"), &mut examples);
  let mut corpora = vec![
    load("compiler's own source", compiler_paths()),
    load("examples", examples),
  ];
  match dotfiles_paths() {
    Some(paths) => corpora.push(load("nixos-dotfiles", paths)),
    None => corpora.push(Corpus {
      name: "nixos-dotfiles",
      files: Vec::new(),
      total: 0,
    }),
  }
  let text = report(&corpora);
  println!("{text}");
  assert!(
    corpora[0].files.len() > 100,
    "the compiler corpus should lex"
  );
  assert!(corpora[1].files.len() > 50, "the examples should lex");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(root.join("docs/CONSTRUCT_CENSUS.md"), text).expect("should write the census");
  }
}
