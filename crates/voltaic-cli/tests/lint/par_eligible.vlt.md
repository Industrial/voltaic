# par_eligible

#528. A sequential list comprehension whose body calls a pure function over a `Vec`
source, with a captured `u64`: its row holds nothing `par` refuses, and its element, its
result and its capture are all known-sendable, so the `par` hint `VLT1007` offers it
([doc 141 §8](<../../../../docs/141 - Names, Records and Declarations.md#8-528--par-as-a-hint-and-a-code-action>)).
`score` has no loop, since a loop may `diverge`, which `par` refuses too.

The expectation is **empty**: the lint is `allow` by default, so a build prints nothing.
The language server reads it, and `par_hint.rs` applies its action, `par ` before the `[`,
and builds and runs the result.

```voltaic
score : u64 -> u64
score n = n * n + n / 3

main =
  starts = [27, 97, 871] : Vec u64
  offset = 1 : u64
  scores = [score s + offset | s in starts]
  print "{scores | ?}"
```
