# Rust keywords

A Voltaic name may be a Rust keyword, such as `type` or `match`. `rust_word` writes such a
name as a raw identifier, `r#match`, so the generated line is valid Rust. `RUST_KEYWORDS`
is Rust's strict and reserved keywords, and `UNESCAPABLE` the four words a raw identifier
cannot spell, which are written unchanged.

```voltaic
pub const RUST_KEYWORDS : &[&str] = &["abstract", "as", "async", "await", "become", "box", "break", "const", "continue", "do", "dyn", "else", "enum", "extern", "false", "final", "fn", "for", "gen", "if", "impl", "in", "let", "loop", "macro", "match", "mod", "move", "mut", "override", "priv", "pub", "ref", "return", "static", "struct", "trait", "true", "try", "type", "typeof", "union", "unsafe", "unsized", "use", "virtual", "where", "while", "yield"]
pub const UNESCAPABLE : &[&str] = &["crate", "self", "Self", "super"]

pub rust_word : &str -> String
rust_word text =
  | UNESCAPABLE.contains (&text) =
    return text.to_string ()

  | !RUST_KEYWORDS.contains (&text) =
    return text.to_string ()
  prefix = "r#"
  format! \-> "{prefix}{text}"

test "an ordinary name is unchanged"
  assert_eq! \-> rust_word "count" \-> "count"
  assert_eq! \-> rust_word "ref_count" \-> "ref_count"
  assert_eq! \-> rust_word "reference" \-> "reference"

test "a rust keyword is escaped, because the generated line is rustc's to read"
  assert_eq! \-> rust_word "ref" \-> "r#ref"
  assert_eq! \-> rust_word "struct" \-> "r#struct"
  assert_eq! \-> rust_word "match" \-> "r#match"

test "the four raw-identifier refusals are left alone"
  mut it = UNESCAPABLE.into_iter ()
  loop
    Some word = it.next () else break
    assert_eq! \-> rust_word word \-> word.to_string ()

test "every unescapable word is a rust keyword, or the list is wrong"
  mut it = UNESCAPABLE.into_iter ()
  loop
    Some word = it.next () else break
    assert! \-> !RUST_KEYWORDS.contains word

test "the list holds no duplicate"
  mut seen : Vec (&str) = Vec::new ()
  mut it = RUST_KEYWORDS.into_iter ()
  loop
    Some word = it.next () else break
    assert! \-> !seen.as_slice ().contains word \-> "{word} is listed twice"
    seen.push word
```
