# The implied subject of a refinement

Inside a parameter's `where`, a bare member name is a member of the parameter, so `(xs
where len > 1)` means `(xs where xs.len > 1)`. A name that is a parameter keeps meaning
that parameter, which is why `get` still says `xs.len`. The spelling that names the
parameter keeps parsing, and `voltaic fmt` prints this one.

```voltaic
head : &[i64] -> i64
head (xs where len > 0) = xs[0]

get : &[i64] -> usize -> i64
get xs (i where i < xs.len) = xs[i]

second : &[i64] -> i64
second (xs where len > 1) = xs[1]

main : ()
main =
  ys = [4, 5, 6]
  println! \-> "{(head (&ys))} {(get (&ys) 2)} {(second (&ys))}"
  ()
```
