# par_io

#528. The same shape as `par_eligible`, but the body prints: its row holds `io`, which a
`par` body may not, so the `par` hint `VLT1007` is withheld, and its action never offers a
program `par` would refuse with `VLT0154`
([doc 141 §8](<../../../../docs/141 - Names, Records and Declarations.md#8-528--par-as-a-hint-and-a-code-action>)).

```voltaic
shown : u64 -> u64
shown n =
  print "{n}"
  n

main =
  starts = [27, 97, 871] : Vec u64
  echoed = [shown s | s in starts]
  print "{echoed | ?}"
```
