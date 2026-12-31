# A string hole in the previous spelling

Voltaic 2 wrote a string hole as `#{x}`; Voltaic 3 writes `{x}`. The old spelling still
lexes, as a `#` followed by a hole, and prints a stray `#`. `hash_sites` finds each
string where a text part ending in `#` is followed by a hole, and returns the string's
span with the hole's source, for the lint in [`lint`](lint.vlt.md) to report with
`hash_message` and `hash_help`.

```voltaic
import voltaic_diag.Span
import voltaic_lexer.{StrPart, TokenKind}

pub(crate) hash_message : &str -> String
hash_message hole = format "`\#{{{hole}}}` in a string prints a `\#` before the value: in Voltaic 3 the hole is `{{{hole}}}`"

pub(crate) hash_help : &str -> String
hash_help hole = format "write `{{{hole}}}` for the hole; if the `\#` is meant, write `\#{{{{` to print a literal `\#{{`, or run `voltaic migrate --interpolation`"

pub(crate) hash_sites : &str -> Vec (Span, String)
hash_sites source =
  | (voltaic_lexer.lex source).map (lexed -> voltaic_parser.contextual_keywords $ &lexed) is Ok tokens =
    found = Vec.new!
    it = tokens.iter!
    loop
      Some token = it.next! else break
      | &token.kind is TokenKind.Str { parts, .. } =
        mut at = 1
        loop
          | not (at < parts.len!) =
            break
          at += 1
          | &parts[at - 2] is StrPart.Text text and &parts[at - 1] is StrPart.Interp { tokens = inner, .. } =
            | not text.ends_with '#' = ()
            | _                      =
              hole =
                | inner.is_empty! = "x".to_string!
                | _               = source[inner[0].span.0..inner[inner.len! - 1].span.1].to_string!
              found.push (token.span, hole)
    found
  | _                                                                                                  = Vec.new!

test "a Voltaic 2 hole is found"
  assert_eq (hash_sites "main = print \"a #{{n}}\"\n").len! 1

test "the escaped literal and a raw string are silent"
  assert $ (hash_sites "main = print \"a #{{{{n}}}}\"\n").is_empty!
  assert $ (hash_sites "main = print r\"a #{{n}}\"\n").is_empty!

test "migrate's output is silent"
  moved = crate.legacy.legacy_interpolation "main = print \"a #{{n}} b\"\n"
  assert (hash_sites $ &moved).is_empty!
```
