# What a shared argument keeps

A name a call cannot change keeps what is known about it. `xs` is a shared reference, so
`get xs 1` leaves `xs.len > 1` standing for `head xs`, and passing `xs` and the range's
binder to `get` keeps `i < xs.len`.

```voltaic
head : &[i64] -> i64
head (xs where len > 0) = xs[0]

get : &[i64] -> usize -> i64
get xs (i where i < xs.len) = xs[i]

second : &[i64] -> i64
second (xs where len > 1) = get xs 1 + head xs

total : &[i64] -> i64
total xs =
  mut sum = 0
  mut it = (0..xs.len ()).into_iter ()
  loop
    Some i = it.next () else break
    sum += get xs i
  sum

main : ()
main =
  ys = [4, 5, 6]
  println! \-> "{(second (&ys))} {(total (&ys))}"
  ()
```
