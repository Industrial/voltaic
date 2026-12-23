# `par` before a list literal

`par` is read only before a list comprehension. Before a list literal it is refused rather
than read as a call of something named `par`.

```voltaic
main : ()
main =
  xs = par [1, 2, 3]
  println! \-> "{(.len xs)}"
  ()
```
