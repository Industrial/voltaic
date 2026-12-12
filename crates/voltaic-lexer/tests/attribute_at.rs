//! `@` at the start of an item line is an attribute: the same trivia as `#[…]`.

use voltaic_lexer::{TokenKind, TriviaKind, lex};

fn attributes(src: &str) -> Vec<(TriviaKind, String)> {
  lex(src)
    .expect("should lex")
    .into_iter()
    .flat_map(|t| t.leading)
    .filter(|t| matches!(t.kind, TriviaKind::Attribute | TriviaKind::InnerAttribute))
    .map(|t| (t.kind, t.text))
    .collect()
}

fn one(src: &str) -> String {
  let found = attributes(src);
  assert_eq!(found.len(), 1, "{src:?}");
  found[0].1.clone()
}

#[test]
fn a_bare_word_is_the_attribute() {
  assert_eq!(one("@test\nf () = 1\n"), "test");
  assert_eq!(one("@voltaic::opaque\nf () = 1\n"), "voltaic::opaque");
}

#[test]
fn juxtaposed_words_are_a_list() {
  assert_eq!(
    one("@derive Debug Clone\ndata T {}\n"),
    "derive(Debug, Clone)"
  );
  assert_eq!(
    one("@voltaic::lowering closure static\nf () = 1\n"),
    "voltaic::lowering(closure, static)"
  );
}

#[test]
fn a_word_then_a_string_is_a_key_value() {
  assert_eq!(
    one("@doc alias \"vertices\"\nf () = 1\n"),
    "doc(alias = \"vertices\")"
  );
  assert_eq!(one("@doc \"text\"\nf () = 1\n"), "doc = \"text\"");
}

/// Industrial/voltaic#52: `@voltaic::refine check = Port::parse` names a
/// function, so the value after `=` is a path rather than a string.
#[test]
fn a_word_equals_a_path_is_a_key_value() {
  assert_eq!(
    one("@voltaic::refine check = Port::parse\ndata Port = Port u16\n"),
    "voltaic::refine(check = Port::parse)"
  );
  assert_eq!(
    voltaic_lexer::attribute_spelling("voltaic::refine(check = Port::parse)"),
    Some("voltaic::refine check = Port::parse".to_string()),
    "the formatter writes it back the way it was written"
  );
}

#[test]
fn a_stray_equals_is_not_an_attribute() {
  assert!(attributes("@count = 1\nf () = 1\n").is_empty());
  assert!(attributes("@voltaic::refine check =\nf () = 1\n").is_empty());
}

#[test]
fn a_spaced_group_is_a_call() {
  assert_eq!(
    one("@cfg all (unix, target_arch \"x86_64\")\nf () = 1\n"),
    "cfg(all(unix, target_arch = \"x86_64\"))"
  );
}

#[test]
fn a_glued_paren_is_raw_rust() {
  assert_eq!(
    one("@serde(rename_all = \"camelCase\")\ndata T {}\n"),
    "serde(rename_all = \"camelCase\")"
  );
}

#[test]
fn bang_is_the_inner_attribute() {
  assert_eq!(
    attributes("@!voltaic::propagate\nf () = 1\n"),
    vec![(TriviaKind::InnerAttribute, "voltaic::propagate".to_string())]
  );
}

#[test]
fn indented_attributes_above_a_member_count() {
  let src = "data T {\n  @default\n  A,\n}\n";
  assert_eq!(one(src), "default");
}

#[test]
fn a_self_field_is_not_an_attribute() {
  let src = "f (it T) =\n  @count += 1\n  @count\n";
  assert!(attributes(src).is_empty());
  let kinds: Vec<TokenKind> = lex(src)
    .expect("lexes")
    .into_iter()
    .map(|t| t.kind)
    .collect();
  assert!(kinds.contains(&TokenKind::At));
}
