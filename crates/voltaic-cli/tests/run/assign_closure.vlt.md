# assign_closure

#511, run (doc 140 §5.1). A closure body is an inner scope, so `sum = sum + x` inside it
assigns to the enclosing function's `sum` rather than binding a new one.

```voltaic
main =
  sum = 0
  [1, 2, 3].iter!.for_each (\x ->
    sum = sum + x)
  print "{sum}"
```
