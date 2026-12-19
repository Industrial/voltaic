//! `docs/COPY_SIZE.md`: what per-constructor specialisation costs in code size.
//!
//! Industrial/voltaic#83, doc 103 §6.1's *"a code-size report on copies"*. The
//! specialiser copies a template once per constructor it is called at (doc 103
//! §3.3), and erases the template (§3.4). Doc 103 §10.2 shows each copy costs
//! nothing at run time over the helper written by hand; what it does cost is
//! Rust text, once per constructor, and this test measures how much.
//!
//! Every program in the specialised corpus — the run fixtures under
//! `tests/run/` and the law fixtures under `tests/laws/` that declare a
//! template — is built with `voltaic build`. Each `fn __vlt_…` in the output is
//! attributed to the template it copies, and its lines and bytes are counted.
//!
//! **The report is informational: no threshold is gated.** A size budget would
//! have to be a number nobody has a reason for yet, and the gate it would
//! become is the one the report already is: the document is generated and
//! compared byte for byte, as `docs/STATUS.md` and `docs/CONFORMANCE.md` are,
//! so a change that grows or multiplies the copies fails here and reaches a
//! reviewer as a diff to the table.
//!
//! ```bash
//! VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test copy_size
//! ```
//!
//! rewrites the document and then fails.

mod support;

use std::fmt::Write as _;
use std::path::{Path, PathBuf};

fn workspace_root() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..")
}

/// The corpora a report is drawn from, relative to the crate.
const CORPORA: &[&str] = &["tests/run", "tests/laws"];

/// A template as its `.vlt` declares it.
struct Template {
  name: String,
  /// Non-blank, non-comment lines from its signature to its last clause.
  vlt_lines: usize,
}

/// One specialised copy as the generated Rust holds it.
struct Copy {
  name: String,
  rs_lines: usize,
  rs_bytes: usize,
}

/// Every fixture in [`CORPORA`] that declares a template, sorted by path.
fn fixtures() -> Vec<PathBuf> {
  let crate_dir = Path::new(env!("CARGO_MANIFEST_DIR"));
  let mut found = Vec::new();
  for corpus in CORPORA {
    let dir = crate_dir.join(corpus);
    for entry in std::fs::read_dir(&dir).unwrap_or_else(|e| panic!("{}: {e}", dir.display())) {
      let path = entry.expect("should read an entry").path();
      if path.extension().is_some_and(|x| x == "vlt") {
        let text = std::fs::read_to_string(&path).expect("should read the fixture");
        if !templates(&text).is_empty() {
          found.push(path);
        }
      }
    }
  }
  found.sort();
  found
}

/// The higher-kinded variables a signature's constraints bind: `m` and `n` in
/// `Monad m, Monad n => m<a> -> …`, when the type after `=>` applies them.
///
/// Doc 103 §2.2 makes higher-kindedness syntactic, and this reads it the same
/// way: a constraint whose variable is applied, `m<…>`, makes a template.
fn is_template(signature: &str) -> bool {
  let Some((constraints, ty)) = signature.split_once("=>") else {
    return false;
  };
  constraints.split(',').any(|c| {
    c.split_whitespace().nth(1).is_some_and(|var| {
      ty.contains(&format!("{var}<"))
        || ty
          .split_whitespace()
          .collect::<Vec<_>>()
          .windows(2)
          .any(|pair| pair[0].trim_start_matches('(') == var && pair[1] != "->")
    })
  })
}

/// The classes whose members apply their parameter to two arguments, as
/// `p a c`: doc 115 §3's `* -> * -> *` classes, whose instances are copied.
fn two_argument_classes(text: &str) -> Vec<String> {
  let lines: Vec<&str> = text.lines().collect();
  let mut out = Vec::new();
  for (i, line) in lines.iter().enumerate() {
    let Some(header) = line.strip_prefix("class ") else {
      continue;
    };
    let words: Vec<&str> = header.split_whitespace().collect();
    let [class, var] = words.as_slice() else {
      continue;
    };
    let applied_twice = lines[i + 1..]
      .iter()
      .take_while(|l| l.is_empty() || l.starts_with(char::is_whitespace))
      .filter_map(|l| l.split_once(" : ").map(|(_, ty)| ty))
      .any(|ty| {
        let tokens: Vec<&str> = ty.split_whitespace().collect();
        tokens.windows(3).any(|w| {
          w[0].trim_start_matches('(') == *var
            && !w[0].ends_with(')')
            && w[1] != "->"
            && !w[1].ends_with(')')
            && w[2] != "->"
        })
      });
    if applied_twice {
      out.push((*class).to_string());
    }
  }
  out
}

/// Doc 115 §3: each member of an instance of a two-argument class is copied
/// once per constructor it is called at, as `__vlt_<member>_<constructor>`,
/// so it counts as a template here, with its clauses across every instance.
fn copied_members(text: &str) -> Vec<Template> {
  let classes = two_argument_classes(text);
  let mut out: Vec<Template> = Vec::new();
  let mut inside = false;
  for line in text.lines() {
    if !line.starts_with(char::is_whitespace) && !line.is_empty() {
      inside = line
        .strip_prefix("instance ")
        .and_then(|rest| rest.split_whitespace().next())
        .is_some_and(|class| classes.iter().any(|c| c == class));
      continue;
    }
    let member = line.trim();
    if !inside || member.is_empty() || member.starts_with("--") || !member.contains(" = ") {
      continue;
    }
    let name = member.split_whitespace().next().expect("a member name");
    match out.iter_mut().find(|t| t.name == name) {
      Some(held) => held.vlt_lines += 1,
      None => out.push(Template {
        name: name.to_string(),
        vlt_lines: 1,
      }),
    }
  }
  out
}

/// Every template a `.vlt` declares, in source order, then the members of
/// any two-argument class's instances (doc 115 §3).
fn templates(text: &str) -> Vec<Template> {
  let mut out = declared_templates(text);
  out.extend(copied_members(text));
  out
}

/// Every template a `.vlt` declares, in source order.
fn declared_templates(text: &str) -> Vec<Template> {
  let lines: Vec<&str> = text.lines().collect();
  let mut out = Vec::new();
  for (i, line) in lines.iter().enumerate() {
    if line.starts_with(char::is_whitespace) {
      continue;
    }
    let Some((name, signature)) = line.split_once(" : ") else {
      continue;
    };
    if name.contains(char::is_whitespace) || !is_template(signature) {
      continue;
    }
    let clause = format!("{name} ");
    let body = lines[i + 1..]
      .iter()
      .take_while(|l| l.is_empty() || l.starts_with(char::is_whitespace) || l.starts_with(&clause));
    let vlt_lines = 1
      + body
        .filter(|l| {
          let t = l.trim();
          !t.is_empty() && !t.starts_with("--")
        })
        .count();
    out.push(Template {
      name: name.to_string(),
      vlt_lines,
    });
  }
  out
}

/// Every `fn __vlt_…` item in generated Rust, from its `fn` line to the
/// closing brace in the same column.
fn copies(rust: &str) -> Vec<Copy> {
  let lines: Vec<&str> = rust.lines().collect();
  let mut out = Vec::new();
  for (i, line) in lines.iter().enumerate() {
    let indent = line.len() - line.trim_start().len();
    let item = line.trim_start();
    let item = item.strip_prefix("pub ").unwrap_or(item);
    let Some(rest) = item.strip_prefix("fn __vlt_") else {
      continue;
    };
    let name: String = format!("__vlt_{}", rest.split(['<', '(']).next().expect("a name"));
    let close = format!("{}}}", &line[..indent]);
    let end = lines[i..]
      .iter()
      .position(|l| *l == close)
      .unwrap_or_else(|| panic!("`{name}` has no closing brace in its own column:\n{rust}"));
    let item_lines = &lines[i..=i + end];
    out.push(Copy {
      name,
      rs_lines: item_lines.len(),
      rs_bytes: item_lines.iter().map(|l| l.len() + 1).sum(),
    });
  }
  out
}

/// The template `copy` was made from: the longest template name it spells
/// after `__vlt_`, since a constructor suffix follows the name (doc 103 §3.3).
fn template_of<'a>(copy: &str, templates: &'a [Template]) -> Option<&'a Template> {
  templates
    .iter()
    .filter(|t| copy.starts_with(&format!("__vlt_{}_", t.name)))
    .max_by_key(|t| t.name.len())
}

/// `rs` over `vlt`, to one decimal place.
fn ratio(rs: usize, vlt: usize) -> String {
  let tenths = (rs * 10 + vlt / 2) / vlt;
  format!("{}.{}×", tenths / 10, tenths % 10)
}

fn render() -> String {
  let crate_dir = Path::new(env!("CARGO_MANIFEST_DIR"));
  let mut per_template = String::new();
  let mut per_copy = String::new();
  let (mut n_templates, mut n_copies, mut vlt_total, mut rs_lines, mut rs_bytes) = (0, 0, 0, 0, 0);

  for source in fixtures() {
    let text = std::fs::read_to_string(&source).expect("should read the fixture");
    let declared = templates(&text);
    let built = copies(&support::transpile_path(&source).rust);
    let shown = source
      .strip_prefix(crate_dir)
      .expect("a fixture under the crate")
      .display()
      .to_string();

    for copy in &built {
      assert!(
        template_of(&copy.name, &declared).is_some(),
        "{shown} emits `{}`, which copies no template it declares",
        copy.name
      );
    }

    for template in &declared {
      let made: Vec<&Copy> = built
        .iter()
        .filter(|c| template_of(&c.name, &declared).is_some_and(|t| t.name == template.name))
        .collect();
      let lines: usize = made.iter().map(|c| c.rs_lines).sum();
      let bytes: usize = made.iter().map(|c| c.rs_bytes).sum();
      let expansion = if made.is_empty() {
        "—".to_string()
      } else {
        ratio(lines, template.vlt_lines)
      };
      writeln!(
        per_template,
        "| `{shown}` | `{}` | {} | {} | {lines} | {bytes} | {expansion} |",
        template.name,
        template.vlt_lines,
        made.len(),
      )
      .unwrap();
      for copy in &made {
        writeln!(
          per_copy,
          "| `{shown}` | `{}` | `{}` | {} | {} |",
          template.name, copy.name, copy.rs_lines, copy.rs_bytes
        )
        .unwrap();
      }
      n_templates += 1;
      n_copies += made.len();
      vlt_total += template.vlt_lines;
      rs_lines += lines;
      rs_bytes += bytes;
    }
  }

  let mut out = String::new();
  writeln!(out, "# Specialised copies: code size").unwrap();
  writeln!(out).unwrap();
  writeln!(
    out,
    "**What per-constructor specialisation costs in generated Rust.** Doc 103"
  )
  .unwrap();
  writeln!(
    out,
    "§3.3 copies a template once per constructor it is called at, and §3.4 erases"
  )
  .unwrap();
  writeln!(
    out,
    "the template. §10.2 shows a copy costs nothing at run time over the helper"
  )
  .unwrap();
  writeln!(
    out,
    "written by hand; this is what it costs in text, once per constructor."
  )
  .unwrap();
  writeln!(out).unwrap();
  writeln!(
    out,
    "**Generated.** Measured by `crates/voltaic-cli/tests/copy_size.rs` over every"
  )
  .unwrap();
  writeln!(
    out,
    "fixture under `crates/voltaic-cli/tests/run/` and `tests/laws/` that declares a"
  )
  .unwrap();
  writeln!(out, "template, and compared in the gate. Rewrite it with:").unwrap();
  writeln!(out).unwrap();
  writeln!(out, "```bash").unwrap();
  writeln!(
    out,
    "VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test copy_size"
  )
  .unwrap();
  writeln!(out, "```").unwrap();
  writeln!(out).unwrap();
  writeln!(
    out,
    "**Informational: no threshold is gated.** A change that grows or multiplies"
  )
  .unwrap();
  writeln!(
    out,
    "the copies fails the comparison and reaches review as a diff to these tables,"
  )
  .unwrap();
  writeln!(
    out,
    "which is the decision a size budget would otherwise have to make in advance."
  )
  .unwrap();
  writeln!(
    out,
    "Machine code is not measured here: `benchmarks/pairs/specialised_try` gates"
  )
  .unwrap();
  writeln!(
    out,
    "that a copy's optimised IR equals its hand-written twin (doc 103 §10.2)."
  )
  .unwrap();
  writeln!(out).unwrap();
  writeln!(
    out,
    "A template's `.vlt` lines are its signature and clauses, without blank or"
  )
  .unwrap();
  writeln!(
    out,
    "comment lines. A copy's `.rs` lines and bytes are its item in `voltaic build`'s"
  )
  .unwrap();
  writeln!(
    out,
    "output, from `fn` to its closing brace. Expansion is the copies' `.rs` lines"
  )
  .unwrap();
  writeln!(
    out,
    "over the template's `.vlt` lines. A closure-form copy is one `.and_then` chain,"
  )
  .unwrap();
  writeln!(
    out,
    "often on one line, where statement form writes one line per row: bytes are"
  )
  .unwrap();
  writeln!(
    out,
    "the steadier measure. Fixture paths are relative to `crates/voltaic-cli/`."
  )
  .unwrap();
  writeln!(out).unwrap();
  writeln!(out, "## Totals").unwrap();
  writeln!(out).unwrap();
  writeln!(
    out,
    "{n_templates} templates, {vlt_total} lines of Voltaic, produce {n_copies} copies: \
     {rs_lines} lines and {rs_bytes} bytes of Rust ({})",
    ratio(rs_lines, vlt_total)
  )
  .unwrap();
  writeln!(out).unwrap();
  writeln!(out, "## Per template").unwrap();
  writeln!(out).unwrap();
  writeln!(
    out,
    "| Fixture | Template | `.vlt` lines | Copies | `.rs` lines | `.rs` bytes | Expansion |"
  )
  .unwrap();
  writeln!(out, "|---|---|---:|---:|---:|---:|---:|").unwrap();
  out.push_str(&per_template);
  writeln!(out).unwrap();
  writeln!(out, "## Per copy").unwrap();
  writeln!(out).unwrap();
  writeln!(out, "In the order the tables above list the templates.").unwrap();
  writeln!(out).unwrap();
  writeln!(
    out,
    "| Fixture | Template | Copy | `.rs` lines | `.rs` bytes |"
  )
  .unwrap();
  writeln!(out, "|---|---|---|---:|---:|").unwrap();
  out.push_str(&per_copy);
  out.push_str(&open_record_section());
  out.push_str(&wrapped_data_section());
  out
}

/// Every `data` a `.vlt` declares whose fields apply a parameter, as
/// `name (f String)`: doc 115 §5's data over a type constructor, which is
/// copied once per wrapper it is used at. Its `.vlt` lines are the header and
/// the field lines, without blank or comment lines.
fn wrapped_data(text: &str) -> Vec<Template> {
  let lines: Vec<&str> = text.lines().collect();
  let mut out = Vec::new();
  for (i, line) in lines.iter().enumerate() {
    let Some(name) = line
      .strip_prefix("pub data ")
      .or_else(|| line.strip_prefix("data "))
    else {
      continue;
    };
    let name = name.trim();
    if name.is_empty() || name.contains(char::is_whitespace) || name.contains('=') {
      continue;
    }
    let fields: Vec<&str> = lines[i + 1..]
      .iter()
      .take_while(|l| l.is_empty() || l.starts_with(char::is_whitespace))
      .filter(|l| {
        let t = l.trim();
        !t.is_empty() && !t.starts_with("--")
      })
      .copied()
      .collect();
    let applies = fields.iter().any(|f| {
      let words: Vec<&str> = f.split_whitespace().collect();
      words.len() > 2
        && words[1]
          .strip_prefix('(')
          .is_some_and(|head| !head.is_empty() && head.chars().all(|c| c.is_ascii_lowercase()))
    });
    if applies {
      out.push(Template {
        name: name.to_string(),
        vlt_lines: 1 + fields.len(),
      });
    }
  }
  out
}

/// The structs `rust` holds for the data type `name`: every `struct` whose name
/// is `name` followed by a wrapper's, as `UserOption` for `User`.
fn specialised_structs(rust: &str, name: &str) -> Vec<Copy> {
  let lines: Vec<&str> = rust.lines().collect();
  let mut out = Vec::new();
  for (i, line) in lines.iter().enumerate() {
    let Some(rest) = line
      .strip_prefix("pub ")
      .unwrap_or(line)
      .strip_prefix("struct ")
    else {
      continue;
    };
    let spelled = rest.split([' ', '<', '{']).next().unwrap_or_default();
    let Some(wrapper) = spelled.strip_prefix(name) else {
      continue;
    };
    if !wrapper.starts_with(char::is_uppercase) {
      continue;
    }
    let (rs_lines, rs_bytes) = item_from(&lines, i);
    out.push(Copy {
      name: spelled.to_string(),
      rs_lines,
      rs_bytes,
    });
  }
  out
}

fn wrapped_data_section() -> String {
  let crate_dir = Path::new(env!("CARGO_MANIFEST_DIR"));
  let mut rows = String::new();
  for corpus in CORPORA {
    let dir = crate_dir.join(corpus);
    let mut paths: Vec<PathBuf> = std::fs::read_dir(&dir)
      .unwrap_or_else(|e| panic!("{}: {e}", dir.display()))
      .map(|e| e.expect("should read an entry").path())
      .filter(|p| p.extension().is_some_and(|x| x == "vlt"))
      .collect();
    paths.sort();
    for source in paths {
      let text = std::fs::read_to_string(&source).expect("should read the fixture");
      let declared = wrapped_data(&text);
      if declared.is_empty() {
        continue;
      }
      let rust = support::transpile_path(&source).rust.clone();
      let shown = source
        .strip_prefix(crate_dir)
        .expect("a fixture under the crate")
        .display()
        .to_string();
      for data in &declared {
        let structs = specialised_structs(&rust, &data.name);
        let names: Vec<String> = structs.iter().map(|s| format!("`{}`", s.name)).collect();
        let lines: usize = structs.iter().map(|s| s.rs_lines).sum();
        let bytes: usize = structs.iter().map(|s| s.rs_bytes).sum();
        writeln!(
          rows,
          "| `{shown}` | `{}` | {} | {} | {lines} | {bytes} | {} |",
          data.name,
          data.vlt_lines,
          names.join(", "),
          ratio(lines, data.vlt_lines)
        )
        .unwrap();
      }
    }
  }
  let mut out = String::new();
  writeln!(out).unwrap();
  writeln!(out, "## Specialised structs").unwrap();
  writeln!(out).unwrap();
  writeln!(
    out,
    "Each data type over a type constructor (#136, doc 115 §5) and the structs it"
  )
  .unwrap();
  writeln!(
    out,
    "became, one per wrapper it is used at, named by joining the two names. A"
  )
  .unwrap();
  writeln!(
    out,
    "struct's `.rs` lines and bytes are its item, from `struct` to its closing"
  )
  .unwrap();
  writeln!(
    out,
    "brace, without the derive above it; the data's `.vlt` lines are its header"
  )
  .unwrap();
  writeln!(out, "and its fields.").unwrap();
  writeln!(out).unwrap();
  writeln!(
    out,
    "| Fixture | Data | `.vlt` lines | Structs | `.rs` lines | `.rs` bytes | Expansion |"
  )
  .unwrap();
  writeln!(out, "|---|---|---:|---|---:|---:|---:|").unwrap();
  out.push_str(&rows);
  out
}

/// The specialised-struct table cannot go empty without failing here (#136).
#[test]
fn the_corpus_reports_specialised_structs() {
  let section = wrapped_data_section();
  assert!(
    section.contains("`RowOption`"),
    "no data over a type constructor was specialised:\n{section}"
  );
}

/// A parameter's type is an open record, `{ name String .. }` (#143).
fn is_open_record(signature: &str) -> bool {
  signature.contains('{') && signature.contains("..")
}

/// Every function a `.vlt` declares over an open record, in source order.
fn open_records(text: &str) -> Vec<Template> {
  let lines: Vec<&str> = text.lines().collect();
  let mut out = Vec::new();
  for (i, line) in lines.iter().enumerate() {
    if line.starts_with(char::is_whitespace) {
      continue;
    }
    let Some((name, signature)) = line.split_once(" : ") else {
      continue;
    };
    let name = name.strip_prefix("pub ").unwrap_or(name);
    if name.contains(char::is_whitespace) || !is_open_record(signature) {
      continue;
    }
    let clause = format!("{name} ");
    let body = lines[i + 1..]
      .iter()
      .take_while(|l| l.is_empty() || l.starts_with(char::is_whitespace) || l.starts_with(&clause));
    let vlt_lines = 1
      + body
        .filter(|l| {
          let t = l.trim();
          !t.is_empty() && !t.starts_with("--")
        })
        .count();
    out.push(Template {
      name: name.to_string(),
      vlt_lines,
    });
  }
  out
}

/// The top-level item whose first line is `lines[i]`: its lines and bytes, to
/// the closing brace in column 0.
fn item_from(lines: &[&str], i: usize) -> (usize, usize) {
  let end = lines[i..]
    .iter()
    .position(|l| *l == "}")
    .expect("a top-level item closes in column 0");
  let item = &lines[i..=i + end];
  (item.len(), item.iter().map(|l| l.len() + 1).sum())
}

/// How `name` was lowered in `rust`, and what that cost: the kind, the number
/// of items, and their lines and bytes.
///
/// A copied function is its copies, `fn __vlt_<name>_<record>`. A function
/// lowered through a trait is the generic function, the trait its bound names
/// and every impl of that trait; a trait two functions share is counted for
/// each.
fn lowering(rust: &str, name: &str) -> (&'static str, usize, usize, usize) {
  let lines: Vec<&str> = rust.lines().collect();
  let copy = format!("fn __vlt_{name}_");
  let copies: Vec<usize> = (0..lines.len())
    .filter(|&i| {
      lines[i]
        .strip_prefix("pub ")
        .unwrap_or(lines[i])
        .starts_with(&copy)
    })
    .collect();
  if !copies.is_empty() {
    let (mut n, mut b) = (0, 0);
    for &i in &copies {
      let (l, bytes) = item_from(&lines, i);
      n += l;
      b += bytes;
    }
    return ("copies", copies.len(), n, b);
  }
  let head = format!("fn {name}<");
  let Some(at) = lines
    .iter()
    .position(|l| l.strip_prefix("pub ").unwrap_or(l).starts_with(&head))
  else {
    return ("—", 0, 0, 0);
  };
  let bound = lines[at..]
    .iter()
    .find_map(|l| l.trim().split_once(": __vlt_record_").map(|(_, rest)| rest))
    .map(|rest| format!("__vlt_record_{}", rest.trim_end_matches(',')))
    .expect("a trait-lowered function names its trait");
  let (mut n, mut b) = item_from(&lines, at);
  let mut items = 1;
  for (i, line) in lines.iter().enumerate() {
    let opens = line.strip_prefix("pub ").unwrap_or(line) == format!("trait {bound} {{")
      || line.starts_with(&format!("impl {bound} for "));
    if opens {
      let (l, bytes) = item_from(&lines, i);
      n += l;
      b += bytes;
      items += 1;
    }
  }
  ("trait", items, n, b)
}

fn open_record_section() -> String {
  let crate_dir = Path::new(env!("CARGO_MANIFEST_DIR"));
  let mut rows = String::new();
  for corpus in CORPORA {
    let dir = crate_dir.join(corpus);
    let mut paths: Vec<PathBuf> = std::fs::read_dir(&dir)
      .unwrap_or_else(|e| panic!("{}: {e}", dir.display()))
      .map(|e| e.expect("should read an entry").path())
      .filter(|p| p.extension().is_some_and(|x| x == "vlt"))
      .collect();
    paths.sort();
    for source in paths {
      let text = std::fs::read_to_string(&source).expect("should read the fixture");
      let declared = open_records(&text);
      if declared.is_empty() {
        continue;
      }
      let rust = support::transpile_path(&source).rust.clone();
      let shown = source
        .strip_prefix(crate_dir)
        .expect("a fixture under the crate")
        .display()
        .to_string();
      for function in &declared {
        let (kind, items, lines, bytes) = lowering(&rust, &function.name);
        writeln!(
          rows,
          "| `{shown}` | `{}` | {} | {kind} | {items} | {lines} | {bytes} | {} |",
          function.name,
          function.vlt_lines,
          ratio(lines, function.vlt_lines)
        )
        .unwrap();
      }
    }
  }
  let mut out = String::new();
  writeln!(out).unwrap();
  writeln!(out, "## Open records").unwrap();
  writeln!(out).unwrap();
  writeln!(
    out,
    "Each function over an open record (#143) and the lowering it got. A `trait`"
  )
  .unwrap();
  writeln!(
    out,
    "function is one generic over a generated field-access trait, counted as the"
  )
  .unwrap();
  writeln!(
    out,
    "function, the trait and one impl per record; a trait two functions share is"
  )
  .unwrap();
  writeln!(
    out,
    "counted for each. A `copies` function moves a field out of a record it owns,"
  )
  .unwrap();
  writeln!(out, "and is counted as its copies, one per record.").unwrap();
  writeln!(out).unwrap();
  writeln!(
    out,
    "| Fixture | Function | `.vlt` lines | Lowering | Items | `.rs` lines | `.rs` bytes | Expansion |"
  )
  .unwrap();
  writeln!(out, "|---|---|---:|---|---:|---:|---:|---:|").unwrap();
  out.push_str(&rows);
  out
}

#[test]
fn copy_size_is_current() {
  let path = workspace_root().join("docs/COPY_SIZE.md");
  let rendered = render();

  if std::env::var("VOLTAIC_UPDATE").is_ok() {
    std::fs::write(&path, &rendered).expect("should write COPY_SIZE.md");
    panic!("updated docs/COPY_SIZE.md — review the diff rather than absorbing it");
  }

  let found = std::fs::read_to_string(&path).unwrap_or_default();
  assert_eq!(
    rendered, found,
    "docs/COPY_SIZE.md is out of date. A copy grew, shrank, appeared or went away: \
     VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test copy_size"
  );
}

/// The report is not vacuous: the corpus has templates, and they have copies.
///
/// Without this a change that stopped the specialiser from copying anything
/// would regenerate an empty table and pass.
#[test]
fn the_corpus_produces_copies() {
  let fixtures = fixtures();
  assert!(
    !fixtures.is_empty(),
    "tests/run and tests/laws should declare at least one template"
  );
  let total: usize = fixtures
    .iter()
    .map(|f| copies(&support::transpile_path(f).rust).len())
    .sum();
  assert!(total > 0, "no fixture produced a specialised copy");
}

/// Both lowerings of an open record are in the corpus, so the report's open
/// record table cannot go empty without failing here (#143).
#[test]
fn the_corpus_reports_both_open_record_lowerings() {
  let section = open_record_section();
  assert!(
    section.contains("| trait |"),
    "no trait-lowered open record:\n{section}"
  );
  assert!(
    section.contains("| copies |"),
    "no copied open record:\n{section}"
  );
}

/// The readers above say what they claim to, on shapes the corpus holds.
#[test]
fn templates_are_read_by_their_applied_constraint() {
  assert!(is_template(" Monad m => m<a> -> m<b>"));
  assert!(is_template(" Monad m, Monad n => m<a> -> n<b>"));
  assert!(!is_template(" Show a => a -> String"));
  assert!(!is_template(" u8 -> u8"));
  let named = [
    Template {
      name: "t".into(),
      vlt_lines: 1,
    },
    Template {
      name: "t_p".into(),
      vlt_lines: 1,
    },
  ];
  assert_eq!(
    template_of("__vlt_t_p_option", &named).map(|t| t.name.as_str()),
    Some("t_p")
  );
  assert_eq!(
    template_of("__vlt_t_option", &named).map(|t| t.name.as_str()),
    Some("t")
  );
  assert!(template_of("__vlt_u_option", &named).is_none());
  assert_eq!(ratio(23, 10), "2.3×");
}
