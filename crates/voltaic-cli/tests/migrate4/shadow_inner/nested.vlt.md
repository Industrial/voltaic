# A shadow inside a shadow

`deep` rebinds `n` in an inner block and again in a block inside that one. Both would take
the name `n_inner`, and the innermost would then assign the middle one, so the rewrite
refuses the file at the innermost binding and leaves it to its author.

```voltaic
deep : i64 -> i64
deep n =
  | n > 0 =
    n = n + 1
    | n > 1 =
      n = n * 2
      println! \-> "{n}"
    println! \-> "{n}"
  n

main : ()
main = println! \-> "{(deep 1)}"
```
