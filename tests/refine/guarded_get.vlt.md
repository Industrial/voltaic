# Indexing under a branch condition

`get xs i` inside `if i < xs.len` compiles, because the branch condition is a hypothesis
the solver has.

```voltaic
get : &[i64] -> usize -> i64
get xs (i where i < xs.len) = xs[i]

pick : &[i64] -> usize -> i64
pick xs i =
  | i < xs.len () = get xs i
  | _             = -1

main : ()
main =
  ys = [10, 20, 30]
  println! \-> "{(pick (&ys) 1)} {(pick (&ys) 7)}"
  ()
```
