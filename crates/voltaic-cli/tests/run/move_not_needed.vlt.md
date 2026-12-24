# move_not_needed

#519, run (doc 141 §8.2). A closure handed to `map` and used in place does not escape, so
it is not `move`, and `k` is still the caller's afterwards.

```voltaic
main =
  k            = 10
  xs : Vec i32 = vec![1, 2]
  ys : Vec i32 = (xs.iter ().map (x -> x + k)).collect ()
  print "{ys:?} {k}"
```
