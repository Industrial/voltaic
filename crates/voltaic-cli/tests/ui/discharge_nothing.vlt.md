# `else` on a value that cannot fail

An `else` needs a value that can fail or be absent. `n` is a plain number, so VLT0701
names the `else` and suggests writing the fallible call on its left.

```voltaic
main : ()
main =
  n = 5
  println! \-> "{(n else 1)}"
  ()
```
