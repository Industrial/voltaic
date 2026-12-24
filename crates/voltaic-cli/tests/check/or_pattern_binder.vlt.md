# `or` after `is` in a ladder row that binds

#506: in a ladder row a test may bind, so `| x is Some 0 or b =` reads `b` as a second
alternative that binds a name the first does not. That reaches rustc as `Some(0) | b`, which
is `E0408` (*variable not bound in all patterns*): rustc's check, mapped back onto this line
([doc 139 §3.1](<../../../../docs/139 - Voltaic 4 Tokens.md#31-the-40-spelling-and-the-grammar>)).

```voltaic
pick : Option u8 -> u8
pick x =
  | x is Some 0 or b = 1
  | _                = 0

main : ()
main =
  print "{(pick (Some 0))}"
  ()
```
