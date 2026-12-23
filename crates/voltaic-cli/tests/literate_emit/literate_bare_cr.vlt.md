# A bare carriage return

This sentence has a barecarriage return in it, which rustc rejects in a doc comment.

```voltaic
main : ()
main =
  println! \-> "ok"
  ()
```
