# macro_ambiguous

#510, `VLT0174`. Rust keeps macros and functions in separate namespaces and Voltaic's call
site does not, so a called name that is both a function of the file and a `macro_rules!`
in it is refused rather than guessed: [doc 139 §7.5](<../../../../docs/139 - Voltaic 4 Tokens.md#75-diagnostics>).

```voltaic
rust """
  macro_rules! width {{
      ($e:expr) => {{{{
          $e.len()
      }}}};
  }}
"""

width : &str -> usize
width s = s.len ()

main : ()
main =
  n = width "abc"
  print "{n}"
  ()
```
