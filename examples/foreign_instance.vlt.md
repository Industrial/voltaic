# Instances for foreign types

An instance for a type this file does not declare has no `data` to sit under, so it is a
top-level block headed by the class and the type, with no keyword. `Describe u32` and
`Describe String` below are `impl Describe for u32` and `impl Describe for String`: the
class is this file's, so the orphan rule is met, and the types are the standard
library's. Each member takes its signature from the class above it. A block for a type
the file does declare belongs under its `data` instead.
[Doc 141](<../docs/141 - Names, Records and Declarations.md>) §4.1 is the design, and
[`specialised`](specialised.vlt.md) shows the same home for a constructor class,
`Monad Option`.

```voltaic
class Describe
  describe : &Self -> String

Describe u32
  describe it = format "the number {it}"

Describe String
  describe it = format "the word {it}"

main =
  n : u32 = 7
  word    = String.from "seven"
  print "{n.describe!}"
  print "{word.describe!}"
```
