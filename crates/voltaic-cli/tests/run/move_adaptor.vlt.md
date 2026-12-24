# move_adaptor

#519, run (doc 141 §8.2). An iterator chain returned as an `impl Iterator` carries its
closure out of the function, and the closure reads `k`, so it is written `move`; the
vector it filters is consumed by `into_iter` and needs nothing.

```voltaic
above : Vec i32 -> i32 -> impl Iterator<Item = i32>
above xs k = xs.into_iter ().filter (x -> *x > k)

main =
  kept : Vec i32 = (above (vec![1, 5, 3, 8]) 2).collect ()
  print "{kept:?}"
```
