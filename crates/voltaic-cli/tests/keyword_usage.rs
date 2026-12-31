//! What each of the lexer's keywords is *for* — and the measurement row 99
//! wave 4 needs before it can cull them to doc 97 §1.4's eleven.
//!
//! # A keyword has two jobs, and §1.4 counts one of them
//!
//! A reserved word either **spells a Voltaic construct** — the parser consumes
//! it — or **shields the generated Rust**, by stopping a user naming a binding
//! after one of Rust's own keywords. §1.4's target of eleven is a count of the
//! first job only.
//!
//! That matters because the second job is load-bearing *today*. When this gate
//! was written Voltaic had no raw-identifier escaping, and `ref = 7` emitted
//! `let ref = 7;`, which rustc rejected. `voltaic_ast::rust_word` (5ebe420) now
//! writes a Rust keyword as `r#name` at a binder and a read (`rust_words.rs`),
//! and 11a8832 added members and `::` paths (`run/keyword_members.vlt`).
//! Industrial/voltaic#183 reached the definition sites — a function's,
//! parameter's, method's, field's, constructor's and type's name
//! (`run/keyword_definitions.vlt`) — and with every emitted identifier escaped,
//! the four keywords that only shielded the output (`struct`, `enum`, `trait`,
//! `await`) were culled, 52 → 48.
//!
//! So **culling to eleven required `r#` escaping at every emitted identifier
//! first**, or the moment `struct` stopped being reserved a definition named
//! `struct` would have emitted invalid Rust. Doc 97 §10.46–§10.48 record it.
//!
//! # Why the lexer and not a grep
//!
//! A substring scan cannot answer which keywords are used: `struct`, `enum` and
//! `impl` all appear in `crates/voltaic-emit`'s source as the Rust it *writes*,
//! so grepping the corpus reports every keyword as used. An earlier attempt did
//! exactly that and got 54 of 54.

use std::collections::BTreeMap;
use std::path::{Path, PathBuf};

/// Rust's keywords — strict, reserved and weak, 2024 edition.
///
/// A Voltaic keyword spelling one of these is doing the shielding job even if
/// no construct uses it, so it may not be culled until the emitter escapes
/// identifiers. `crate`, `self`, `Self` and `super` cannot be escaped with `r#`
/// at all, so those must stay reserved permanently. `self` is no longer a
/// keyword (#320), and the parser refuses it as `VLT0118` everywhere but an
/// import and a `self::` path, which shields the output the same way.
const RUST_KEYWORDS: &[&str] = &[
  "abstract", "as", "async", "await", "become", "box", "break", "const", "continue", "crate", "do",
  "dyn", "else", "enum", "extern", "false", "final", "fn", "for", "gen", "if", "impl", "in", "let",
  "loop", "macro", "match", "mod", "move", "mut", "override", "priv", "pub", "ref", "return",
  "self", "static", "struct", "super", "trait", "true", "try", "type", "typeof", "union", "unsafe",
  "unsized", "use", "virtual", "where", "while", "yield",
];

fn workspace_root() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .parent()
    .and_then(Path::parent)
    .expect("the crate sits two levels below the repository root")
    .to_path_buf()
}

/// Each reserved keyword variant and the word it spells, read from
/// `keyword.vlt`'s `Keyword.from_text` rows.
///
/// Textual, because the lexer exports no table of them. A spelling this misses
/// shows up as a short count, which the assertion below notices.
fn spellings() -> BTreeMap<String, String> {
  rows("from_text")
}

/// Each contextual keyword variant and its word, from the `Keyword.contextual`
/// rows: the words #524–#527 took off the reserved list that still spell a
/// construct where `voltaic_parser::contextual_keywords` reads them as one.
fn contextual_spellings() -> BTreeMap<String, String> {
  rows("contextual")
}

fn rows(head: &str) -> BTreeMap<String, String> {
  let text =
    std::fs::read_to_string(workspace_root().join("crates/voltaic-lexer/vlt/keyword.vlt.md"))
      .expect("keyword.vlt should be readable");
  let colons = format!("Keyword::{head} \"");
  let dotted = format!("Keyword.{head} \"");
  let mut found = BTreeMap::new();
  let mut lines = text.lines().map(str::trim).peekable();
  while let Some(line) = lines.next() {
    // `from_text`'s rows, `| text is "mut" =`, since plan 99 wave 2 deleted
    // `case` (#32); the arm `"mut" ->` read the same way before it. The
    // equation head is `Keyword.from_text` since the lexer crossed to g4.
    let ladder = if head == "from_text" {
      line.strip_prefix("| text is \"")
    } else {
      None
    };
    let Some(rest) = ladder
      .or_else(|| line.strip_prefix(colons.as_str()))
      .or_else(|| line.strip_prefix(dotted.as_str()))
    else {
      continue;
    };
    let Some((word, tail)) = rest.split_once('"') else {
      continue;
    };
    let Some(after) = tail.trim().strip_prefix('=') else {
      continue;
    };
    let body = if after.trim().is_empty() {
      lines.peek().copied().unwrap_or_default()
    } else {
      after.trim()
    };
    if let Some(variant) = body.strip_prefix("Some ") {
      found.insert(variant.trim().to_string(), word.to_string());
    }
  }
  found
}

/// Every `.vlt` a user could read, plus the compiler's own source.
fn sources() -> Vec<PathBuf> {
  let root = workspace_root();
  let mut found = Vec::new();
  for dir in [
    root.join("examples"),
    root.join("crates/voltaic-cli/tests/ui"),
    root.join("crates/voltaic-cli/tests/lint"),
    root.join("crates/voltaic-cli/tests/run"),
    root.join("tests/run"),
    root.join("tests/unreachable"),
    root.join("benchmarks/pairs"),
  ] {
    collect(&dir, &mut found);
  }
  let generation =
    std::fs::read_to_string(root.join("seed/GENERATION")).expect("GENERATION should be readable");
  for line in generation.lines() {
    let line = line.split('#').next().unwrap_or_default().trim();
    if line.is_empty() {
      continue;
    }
    if let Some(name) = line.split_whitespace().next() {
      collect(&root.join("crates").join(name).join("vlt"), &mut found);
    }
  }
  found.sort();
  found
}

fn collect(dir: &Path, into: &mut Vec<PathBuf>) {
  let Ok(entries) = std::fs::read_dir(dir) else {
    return;
  };
  for entry in entries.flatten() {
    let path = entry.path();
    if path.is_dir() {
      collect(&path, into);
    } else if path.extension().is_some_and(|e| e == "vlt")
      || path.to_string_lossy().ends_with(".vlt.md")
    {
      into.push(path);
    }
  }
}

/// Which keyword variants the parser mentions at all.
fn consumed_by_the_parser() -> Vec<String> {
  let root = workspace_root();
  let mut found = Vec::new();
  let mut files = Vec::new();
  collect(&root.join("crates/voltaic-parser/vlt"), &mut files);
  for path in files {
    let Ok(text) = std::fs::read_to_string(&path) else {
      continue;
    };
    let text = voltaic_driver::voltaic_text(&path, text);
    // `Keyword::Mut` in 3.x, `Keyword.Mut` once the parser crossed to g4.
    for separator in ["Keyword::", "Keyword."] {
      for part in text.split(separator).skip(1) {
        let name: String = part
          .chars()
          .take_while(|c| c.is_alphanumeric() || *c == '_')
          .collect();
        if !name.is_empty() {
          found.push(name);
        }
      }
    }
  }
  found.sort();
  found.dedup();
  found
}

/// The keyword set of Voltaic 4, doc 141 §9's twenty, as #527 closes the cull.
///
/// Eighteen are reserved by the lexer. `and` and `not` are the other two: the
/// parser reads them from their operands (doc 139 §3.3), and the lexer still
/// hands them over as names so that `voltaic migrate` can read a 3.x binding
/// called `not`, so they are counted here from `BOOLEAN_WORDS` rather than from
/// `Keyword::from_text`.
const KEYWORDS: &[&str] = &[
  "data", "class", "type", "where", "pub", "import", "module", "test", "rust", "do", "loop",
  "break", "else", "is", "or", "and", "not", "Self", "true", "false",
];

/// The contextual words, listed beside the keywords as #527 asks: syntax
/// where their neighbours make them so, and ordinary names everywhere else.
///
/// The first twenty left the reserved list at #524–#527 and are
/// `Keyword::contextual`'s rows; most are retired 4.0 spellings that
/// `voltaic migrate` still reads and `retired.vlt.md` refuses in place. The rest
/// were always read by their text alone.
const CONTEXTUAL: &[&str] = &[
  "mut", "const", "static", "impl", "instance", "newtype", "deriving", "errors", "with",
  "continue", "return", "given", "as", "dyn", "fn", "move", "async", "unsafe", "extern", "union",
  "from", "pattern", "infix", "infixl", "infixr", "over", "in", "ref", "unit", "par", "raw", "via",
];

/// **The keyword set is the twenty doc 141 §9 proposed, and the contextual
/// words are listed beside it.**
///
/// A cull or an addition changes one of these lists on purpose. The reserved
/// count went 55 → 52 → 48 → 38 before Voltaic 4 (docs/DECLINED.md, #289 wave
/// 4), and to eighteen with #524–#527.
#[test]
fn the_keyword_set_is_the_twenty() {
  let mut reserved: Vec<String> = spellings().into_values().collect();
  reserved.extend(
    voltaic_lexer::BOOLEAN_WORDS
      .iter()
      .map(|w| (*w).to_string()),
  );
  reserved.sort();
  let mut wanted: Vec<String> = KEYWORDS.iter().map(|w| (*w).to_string()).collect();
  wanted.sort();
  assert_eq!(
    reserved, wanted,
    "the reserved words and the boolean words should be doc 141 section 9's twenty"
  );
  assert_eq!(
    spellings().len(),
    18,
    "eighteen words are reserved by the lexer"
  );
  assert_eq!(
    voltaic_lexer::CONTEXTUAL_WORDS,
    CONTEXTUAL,
    "the contextual words changed; list them here as well"
  );
  for word in voltaic_lexer::BOOLEAN_WORDS {
    assert!(
      voltaic_lexer::Keyword::from_text(word).is_none(),
      "`{word}` is lexed as a name (doc 139 section 3.3)"
    );
  }
  let contextual = contextual_spellings();
  for word in contextual.values() {
    assert!(
      CONTEXTUAL.contains(&word.as_str()),
      "`{word}` is a `Keyword::contextual` row but not a contextual word"
    );
    assert!(
      voltaic_lexer::Keyword::from_text(word).is_none(),
      "`{word}` is contextual and must not also be reserved"
    );
  }
  assert_eq!(
    contextual.len(),
    20,
    "twenty words left the reserved list at #524 to #527"
  );
}

/// **Every keyword either spells a construct or shields the output.**
///
/// A keyword that does neither is dead weight and should be culled — that is
/// what this gate is for, and it is how `not`, `implements` and `pure` were
/// found and removed, taking the set from 55 to 52. A contextual keyword is
/// held to the stricter half: it shields nothing, since it is a name wherever
/// the parser does not read it, so the parser must read it.
#[test]
fn every_keyword_spells_a_construct_or_shields_the_output() {
  let spellings = spellings();
  let consumed = consumed_by_the_parser();

  let idle: Vec<String> = spellings
    .iter()
    .filter(|(variant, word)| {
      !consumed.contains(variant) && !RUST_KEYWORDS.contains(&word.as_str())
    })
    .map(|(variant, word)| format!("{variant} (`{word}`)"))
    .collect();

  assert!(
    idle.is_empty(),
    "these words are reserved, spell no construct the parser reads, and are not \
     Rust keywords — so they shield nothing and cost every program that would \
     use them as a name. Cull them: {idle:#?}"
  );

  let unread: Vec<String> = contextual_spellings()
    .iter()
    .filter(|(variant, _)| !consumed.contains(variant))
    .map(|(variant, word)| format!("{variant} (`{word}`)"))
    .collect();
  assert!(
    unread.is_empty(),
    "these contextual words spell no construct the parser reads, so nothing needs them: \
     {unread:#?}"
  );
}

/// The measurement itself, printed so wave 4 has the numbers.
///
/// It counts the contextual words too, which is #506's criterion for `and` and
/// `not`: a `Keyword::contextual` word where `contextual_keywords` reads it as
/// the keyword, and every other contextual or boolean word by its text, since
/// the parser reads those by their text.
#[test]
fn the_corpus_says_which_keywords_are_live() {
  let mut counts: BTreeMap<String, usize> = BTreeMap::new();
  let mut words: BTreeMap<String, usize> = BTreeMap::new();
  let mut lexed = 0usize;
  let files = sources();
  for path in &files {
    let Ok(text) = std::fs::read_to_string(path) else {
      continue;
    };
    let text = voltaic_driver::voltaic_text(path, text);
    // A file the lexer rejects contributes nothing; several UI fixtures exist
    // precisely to be rejected.
    let Ok(tokens) = voltaic_lexer::lex(&text) else {
      continue;
    };
    lexed += 1;
    for token in &voltaic_parser::contextual_keywords(&tokens) {
      match &token.kind {
        voltaic_lexer::TokenKind::Kw(keyword) => {
          *counts.entry(format!("{keyword:?}")).or_default() += 1;
          if voltaic_lexer::Keyword::from_text(keyword.text()).is_none() {
            *words.entry(keyword.text().to_string()).or_default() += 1;
          }
        }
        voltaic_lexer::TokenKind::Ident(text)
          if voltaic_lexer::BOOLEAN_WORDS.contains(&text.as_str())
            || (CONTEXTUAL.contains(&text.as_str())
              && voltaic_lexer::Keyword::contextual(text).is_none()) =>
        {
          *words.entry(text.clone()).or_default() += 1;
        }
        _ => {}
      }
    }
  }

  assert!(
    lexed > 100,
    "the corpus should hold the examples, the fixtures and the compiler's own \
     source; only {lexed} of {} files lexed",
    files.len()
  );

  let spellings = spellings();
  let unused: Vec<&String> = spellings
    .keys()
    .filter(|variant| !counts.contains_key(*variant))
    .collect();
  let mut ranked: Vec<_> = counts.iter().collect();
  ranked.sort_by(|a, b| a.1.cmp(b.1).then(a.0.cmp(b.0)));

  println!("files lexed:    {lexed} of {}", files.len());
  println!("declared:       {}", spellings.len());
  println!("used at all:    {}", counts.len());
  println!("least-used:     {:?}", &ranked[..ranked.len().min(15)]);
  println!("never used:     {unused:?}");
  println!("contextual:     {words:?}");

  for word in voltaic_lexer::BOOLEAN_WORDS {
    assert!(
      words.get(*word).copied().unwrap_or_default() > 0,
      "`{word}` is one of the twenty and the corpus should use it"
    );
  }

  // Every keyword the corpus never uses should be one Rust needs shielded —
  // otherwise it is the dead weight the gate above rejects. Asserted here too,
  // on the *corpus* rather than on the parser, because the two can disagree: a
  // construct the parser reads and no file exercises is an unexampled
  // construct, which is `construct_coverage`'s business rather than wave 4's.
  for variant in &unused {
    let word = &spellings[*variant];
    assert!(
      RUST_KEYWORDS.contains(&word.as_str()),
      "`{word}` is never used in the corpus and is not a Rust keyword, so it \
       shields nothing — see the gate above"
    );
  }
}
