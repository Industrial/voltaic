# A file whose own marker wins over its crate's

The crate defaults to the test edition, and this file states `4.0`, which allows `probe`.
The file's marker wins, which is how a crate crosses to a new edition one file at a time.

```voltaic
@!voltaic::edition "4.0"

main : ()
main =
  probe = 1
  println! \-> "{probe}"
  ()
```
