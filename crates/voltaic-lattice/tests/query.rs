//! The query layer over Lattice's solved judgements: `type_at`, `scope_at` and
//! `definition_of` (Industrial/voltaic#39, wave 1).
//!
//! The language server's inlay hints and code actions read Lattice through
//! this layer, and completion (#41), hole filling (#53) and inline evaluation
//! (#157) are built on it, so it is tested here, against Lattice alone, with no
//! language-server type in sight.
//!
//! Offsets are found by searching the fixture for a name, never written as
//! numbers, so editing the fixture moves them with it. Every fixture is a file
//! under `tests/query/`.

use std::path::PathBuf;

use voltaic_lattice::{Query, Site};
use voltaic_parser::parse_source;

fn fixture(name: &str) -> (String, Query) {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/query")
    .join(format!("{name}.vlt.md"));
  let source = read_page(&path).expect("the fixture should be readable");
  let program = parse_source(&source).expect("the fixture should parse");
  (source, Query::of(&program))
}

/// The byte offset of the `nth` (from 0) occurrence of `needle` in `source`.
fn at(source: &str, needle: &str, nth: usize) -> usize {
  source
    .match_indices(needle)
    .filter(|(at, _)| !in_comment(source, *at))
    .nth(nth)
    .unwrap_or_else(|| panic!("`{needle}` occurs fewer than {} times", nth + 1))
    .0
}

fn names(query: &Query, offset: usize) -> Vec<String> {
  query.scope_at(offset).into_iter().map(|n| n.name).collect()
}

#[test]
fn a_let_binding_has_the_type_of_its_value() {
  let (source, query) = fixture("positions");
  let typed = query
    .type_at(at(&source, "\n  held", 0) + 3)
    .expect("a binding");
  assert_eq!(typed.name, "held");
  assert_eq!(typed.ty.to_string(), "usize");
  assert_eq!(&source[typed.span.0..typed.span.1], "held");
  assert!(typed.row.is_none(), "a local has no effect row");
}

#[test]
fn a_use_of_a_local_has_the_type_of_its_binding() {
  let (source, query) = fixture("positions");
  let typed = query.type_at(at(&source, "held + 1", 0)).expect("a use");
  assert_eq!(typed.name, "held");
  assert_eq!(typed.ty.to_string(), "usize");
}

#[test]
fn a_use_of_a_definition_carries_its_type_and_its_row() {
  let (source, query) = fixture("positions");
  let typed = query
    .type_at(at(&source, "keep name", 1))
    .expect("a use of `keep`");
  assert_eq!(typed.name, "keep");
  assert_eq!(typed.ty.to_string(), "&str -> usize");
  assert!(
    typed.row.is_some(),
    "a use of a definition carries its effect row"
  );
}

#[test]
fn a_definition_name_has_its_judged_type() {
  let (source, query) = fixture("positions");
  let typed = query
    .type_at(at(&source, "measured", 0))
    .expect("the definition");
  assert_eq!(typed.ty.to_string(), "&str -> usize");
  assert!(typed.row.is_some());
}

#[test]
fn a_parameter_has_its_type_and_its_mode() {
  let (source, query) = fixture("positions");
  let typed = query
    .type_at(at(&source, "measured name", 0) + "measured ".len())
    .expect("the parameter");
  assert_eq!(typed.name, "name");
  assert_eq!(typed.ty.to_string(), "&str");
  assert!(
    typed.mode.is_some(),
    "a parameter carries its inferred mode"
  );
}

#[test]
fn whitespace_has_no_type() {
  let (source, query) = fixture("positions");
  assert_eq!(query.type_at(at(&source, "\n\nmeasured", 0) + 1), None);
}

#[test]
fn scope_holds_the_parameters_the_earlier_bindings_and_the_top_level() {
  let (source, query) = fixture("positions");
  let scope = names(&query, at(&source, "  total\n", 0) + 2);
  for wanted in [
    "held", "total", "name", "keep", "measured", "paired", "later",
  ] {
    assert!(
      scope.contains(&wanted.to_string()),
      "`{wanted}` should be in scope: {scope:?}"
    );
  }
  for unwanted in ["first", "second", "check", "m", "n"] {
    assert!(
      !scope.contains(&unwanted.to_string()),
      "`{unwanted}` is another definition's: {scope:?}"
    );
  }
}

#[test]
fn a_binding_is_not_in_scope_before_it() {
  let (source, query) = fixture("positions");
  let scope = names(&query, at(&source, "\n  held", 0) + 3);
  assert!(scope.contains(&"name".to_string()), "{scope:?}");
  assert!(!scope.contains(&"held".to_string()), "{scope:?}");
  assert!(!scope.contains(&"total".to_string()), "{scope:?}");
}

#[test]
fn a_lambda_parameter_is_in_scope_only_in_its_body() {
  let (source, query) = fixture("positions");
  let inside = names(&query, at(&source, "m > n", 0));
  assert!(inside.contains(&"m".to_string()), "{inside:?}");
  assert!(inside.contains(&"n".to_string()), "{inside:?}");
  let after = names(&query, at(&source, "check 3", 0));
  assert!(!after.contains(&"m".to_string()), "{after:?}");
  assert!(after.contains(&"check".to_string()), "{after:?}");
}

#[test]
fn scope_gives_a_top_level_definition_its_scheme() {
  let (source, query) = fixture("positions");
  // The equation head `keep name = …` is not a recorded name; the call in
  // `measured` is.
  let keep = query
    .scope_at(at(&source, "  total\n", 0) + 2)
    .into_iter()
    .find(|n| n.name == "keep")
    .expect("`keep` is in scope");
  assert_eq!(keep.site, Site::Defined);
  assert_eq!(keep.scheme.body.to_string(), "&str -> usize");
}

#[test]
fn a_definition_is_found_by_name_and_a_local_is_not() {
  let (source, query) = fixture("positions");
  let span = query.definition_of("later").expect("`later` is defined");
  assert_eq!(&source[span.0..span.1], "later");
  assert_eq!(query.definition_of("held"), None);
  assert_eq!(query.definition_of("absent"), None);
}

#[test]
fn lets_lists_the_unwritten_bindings_and_not_the_ascribed_ones() {
  let (source, query) = fixture("positions");
  let lets: Vec<&str> = query
    .lets()
    .iter()
    .map(|(span, _)| &source[span.0..span.1])
    .collect();
  assert!(lets.contains(&"held"), "{lets:?}");
  assert!(
    !lets.contains(&"total"),
    "an ascribed binding needs no hint: {lets:?}"
  );
}

/// #41: every use of a binder, found from any one of them.
///
/// `held` in `measured` and `first` in `later` are different binders of
/// different names; `keep` is a top-level definition used twice. A use answers
/// with its binder, and `uses_of` lists the binder and every use it reaches,
/// and nothing that belongs to another binder.
#[test]
fn uses_of_a_binder_are_its_binding_and_every_reference() {
  let (source, query) = fixture("positions");
  let from_use = query
    .binder_at(at(&source, "held + 1", 0))
    .expect("a binder");
  assert_eq!(from_use.site, Site::Let);
  let spans = query.uses_of(&from_use);
  let texts: Vec<&str> = spans.iter().map(|s| &source[s.0..s.1]).collect();
  assert_eq!(texts, ["held", "held"], "{spans:?}");

  // The equation head `keep name = …` is not a recorded name; the call in
  // `measured` is.
  let keep = query
    .binder_at(at(&source, "keep name", 1))
    .expect("a definition");
  assert_eq!(keep.site, Site::Defined);
  let uses = query.uses_of(&keep);
  assert_eq!(uses.len(), 3, "the definition and its two calls: {uses:?}");
  assert!(uses.iter().all(|s| &source[s.0..s.1] == "keep"));
}

#[test]
fn a_shadowing_binder_owns_its_own_uses() {
  let (source, query) = fixture("positions");
  let first = query
    .binder_at(at(&source, "second = first", 0) + 9)
    .expect("a binder");
  assert_eq!(first.name, "first");
  let uses = query.uses_of(&first);
  assert_eq!(uses.len(), 2, "{uses:?}");
  assert!(uses.iter().all(|s| s.0 > at(&source, "later name", 0)));
}

/// #561: a signature Lattice offers to write uses the Voltaic spelling, so the
/// source it is written into still parses.
#[test]
fn a_written_generic_signature_parses() {
  let (source, query) = fixture("generic_signatures");
  let missing = voltaic_lattice::unwritten(&query.report, &query.outcome);
  let found = missing
    .iter()
    .find(|m| m.name == "total")
    .expect("`total` has no written signature");
  let signature = found.signature.as_ref().expect("its type is resolved");
  assert!(
    !signature.contains('<'),
    "Rust generics leaked: {signature}"
  );
  let written = source.replacen(
    "pub total xs",
    &format!("pub total : {signature}\ntotal xs"),
    1,
  );
  voltaic_parser::parse_source(&written)
    .unwrap_or_else(|e| panic!("the written signature should parse: {e:?}\n{written}"));
}

/// #567: a use inside a string interpolation or a macro argument is a use.
///
/// Lattice types neither in the common (shallow) walk, and used to record
/// nothing inside them, so find-references missed these uses and rename
/// refused every name that had one.
#[test]
fn uses_inside_interpolations_and_macro_arguments_are_recorded() {
  let (source, query) = fixture("interpolated");
  let texts = |needle: &str, nth: usize| -> Vec<&str> {
    let binder = query.binder_at(at(&source, needle, nth)).expect("a binder");
    query
      .uses_of(&binder)
      .iter()
      .map(|s| &source[s.0..s.1])
      .collect()
  };
  assert_eq!(texts("label =", 0), ["label", "label"]);
  assert_eq!(texts("count =", 0), ["count", "count"]);
  assert_eq!(texts("doubled =", 0), ["doubled"; 3]);
  assert_eq!(texts("count =", 1), ["count"; 5]);
  assert_eq!(texts("width =", 0), ["width", "width"]);
}

/// `type_of`'s span for the first occurrence of `text`.
fn spanned(source: &str, text: &str) -> (usize, usize) {
  let start = at(source, text, 0);
  (start, start + text.len())
}

/// #157: an argument is not a name, so `type_at` has nothing for it. `type_of`
/// answers for the expression's own span.
#[test]
fn an_argument_has_the_type_it_solved_to() {
  let (source, query) = fixture("expressions");
  let argument = query
    .type_of(spanned(&source, "double base"))
    .expect("the argument");
  assert_eq!(argument.to_string(), "i32");
  let whole = query
    .type_of(spanned(&source, "add (double base) n"))
    .expect("the call");
  assert_eq!(whole.to_string(), "i32");
}

#[test]
fn a_branch_has_the_type_it_solved_to() {
  let (source, query) = fixture("expressions");
  let branch = query
    .type_of(spanned(&source, "add base 2"))
    .expect("the ladder's row");
  assert_eq!(branch.to_string(), "i32");
}

/// A span no expression has is not an expression.
#[test]
fn a_span_that_is_not_an_expression_has_no_type() {
  let (source, query) = fixture("expressions");
  assert!(query.type_of(spanned(&source, "(double base) n")).is_none());
}

fn read_page(path: impl AsRef<std::path::Path>) -> std::io::Result<String> {
  let path = path.as_ref();
  let text = std::fs::read_to_string(path)?;
  Ok(voltaic_lexer::voltaic_text(path, text))
}

/// Whether `at` is on a comment line: a literate page's prose arrives as
/// `-- |` lines, and a search for code must not land in it.
fn in_comment(source: &str, at: usize) -> bool {
  let start = source[..at].rfind('\n').map_or(0, |n| n + 1);
  source[start..].trim_start().starts_with("--")
}

/// #743: a `&self` receiver binds `self`, typed `&Owner`, and `&mut self`
/// binds it typed `&mut Owner`. Before, the spelling itself was bound, so a
/// body's `self` reached nothing and a method call on it had no receiver type.
#[test]
fn a_borrowed_receiver_binds_self_to_a_reference_to_its_owner() {
  let (source, query) = fixture("receiver");
  for (member, ty) in [("rest it", "&Cursor"), ("bump it", "&mut Cursor")] {
    let typed = query
      .type_at(at(&source, member, 0) + member.len() - 2)
      .expect("the receiver");
    assert_eq!(typed.name, "self", "{member}");
    assert_eq!(typed.ty.to_string(), ty, "{member}");
    let scope = names(&query, at(&source, member, 0) + member.len() + 3);
    assert!(scope.contains(&"self".to_string()), "{member}: {scope:?}");
    assert!(
      !scope.iter().any(|n| n.starts_with('&')),
      "{member}: {scope:?}"
    );
  }
}
