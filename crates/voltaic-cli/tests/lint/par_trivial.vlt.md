# par_trivial

#528. `[x * 2 | x in 0..10]` is admitted and known-sendable, but its body has no call and
its source is a range of ten literal elements: starting the threads costs more than the
work, so the `par` hint `VLT1007` is withheld
([doc 141 §8](<../../../../docs/141 - Names, Records and Declarations.md#8-528--par-as-a-hint-and-a-code-action>)).

```voltaic
main =
  doubled = [x * 2 | x in 0..10]
  print "{doubled | ?}"
```
