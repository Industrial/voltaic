# A typed lambda parameter without brackets

#507: a typed parameter is bracketed, `(c : char) -> …`. Without the brackets,
`c : char -> …` reads as `c` ascribed an arrow type, so it is `VLT0171` (row 9 of
[doc 139 §4.1](<../../../../docs/139 - Voltaic 4 Tokens.md#41-the-40-spelling-the-admission-rule-and-the-ambiguity-table>)).

```voltaic
main : ()
main =
  ok = "abc".chars ().all (c : char -> c.is_ascii ())
  print "{ok}"
  ()
```
