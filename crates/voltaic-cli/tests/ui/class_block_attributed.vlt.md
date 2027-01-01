# An attributed block of this file's class under its type

A block under `data Ledger` headed by `Describe`, a class this file declares, is lowered as
the class's members, which the driver gathers into the `impl`. An attribute above the
header has no `impl` to reach, so rather than drop it the parser refuses the block with
`VLT0148` ([doc 141 §4.6](<../../../../docs/141 - Names, Records and Declarations.md#46-diagnostics>)).
The top-level block `Describe Ledger` is the `instance` it was, attribute and all (#523).

```voltaic
class Describe
  describe : &Self -> String

data Ledger
  total u32

  @cfg test
  Describe
    describe = format "{total} in all"

main =
  print "{(Ledger total: 2).total}"
```
