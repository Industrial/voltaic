# The same program, crossed to the test edition

[`older.vlt.md`](older.vlt.md) with `probe` renamed, which is the rewrite crossing to the test
edition asks for. It is marked with that edition, builds under it, and prints what
`older.vlt.md` prints.

```voltaic
@!voltaic::edition "test"

main : ()
main =
  probed = 1
  println! \-> "probe is {probed}"
  ()
```
