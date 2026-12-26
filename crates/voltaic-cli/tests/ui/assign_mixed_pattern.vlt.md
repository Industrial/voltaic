# assign_mixed_pattern

VLT0303 (#511, doc 140 §5.5): in an inner scope, `(low, fresh) = …` would assign `low`,
which is bound outside, and bind `fresh`, which is new. One `=` cannot do both, so neither
reading is chosen for the author.

```voltaic
main =
  low = 1
  | low > 0 =
    (low, fresh) = (2, 3)
    print "{fresh}"
  print "{low}"
```
