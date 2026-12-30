# macro_value_braces

A braced string passed straight to a macro as a value (not as its format string) keeps the meaning it has in Voltaic: "{{" is one brace (#387).

```voltaic
rust """
  macro_rules! width {{
      ($e:expr) => {{{{
          $e.len()
      }}}};
  }}
"""

main =
  assert_eq "{{" "{{"
  assert_eq "a}}b" "a}}b"
  print "{{"
  n = width "{{x}}"
  print "{n}"
```
