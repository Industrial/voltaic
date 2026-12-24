# A constructor as a lambda parameter

#507: a lambda's parameter is a name, `_`, `()`, a bracketed tuple or a bracketed typed
name, because it cannot fail to match, so `(Some x -> x)` is `VLT0171` and its help points
at a ladder (row 17 of
[doc 139 §4.1](<../../../../docs/139 - Voltaic 4 Tokens.md#41-the-40-spelling-the-admission-rule-and-the-ambiguity-table>), §12 OQ5).

```voltaic
main : ()
main =
  pick = (Some x -> x)
  print "{(pick (Some 1u8))}"
  ()
```
