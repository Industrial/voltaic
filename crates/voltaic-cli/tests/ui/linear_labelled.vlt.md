# A `break` out of a labelled body that skips a linear parameter

A `break 'done` out of the body labelled `settle tx early = 'done` leaves the block, not the
function, so a parameter held before the block is still held after it. The path through the
`break` never consumes `tx`, and the path past it does, so the block's end refuses the
difference as a ladder's end does (#526, #144).

```voltaic
@linear
data Transaction
  id u32

  commit : Self -> u32
  commit =
    Transaction {
      id = id_local,
    } = it
    id_local

settle : Transaction -> bool -> u32
settle tx early = 'done
  | early =
    break 'done 0
  tx.commit!

main : ()
main =
  print "{(settle (Transaction id: 1) false)}"
  ()
```
