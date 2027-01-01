# mut_inferred_nested

#518, run (doc 141 §4.2 source 1). A binding inside a loop, inside a guard row or inside a
cursor loop the parser folds into a `for` is mutated like any other, though the ordinary
walk outside the deep scope records no such binding; the driver asks a deep walk for it. A
cursor drawn from a `str` by `chars` steps by `next`, and one made `peekable` by `peek`, with
or without the standard library's sidecar.

```voltaic
nested : &[usize] -> usize
nested xs =
  total = 0
  it = xs.iter!
  loop
    Some x = it.next! else break
    | *x > 1 =
      k = 0
      loop
        | k == *x =
          break
        k += 1
      total += k
    | _      =
      k = 0
      k += 1
      total += k
  total

digits : &str -> usize
digits text =
  chars = text.chars!
  _     = chars.next!
  ahead = chars.peekable!
  n     = 0
  loop
    | ahead.peek!.is_none! =
      break
    _ = ahead.next!
    n += 1
  n

main =
  print "{(nested &[1, 2, 3])} {(digits "abcd")}"
```
