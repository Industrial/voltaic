# typo_binding_silent

The half of `VLT1008` that must stay silent (doc 140 §5.6). `counts` is a new inner
binding one edit from `count`, but it is read on the next line, so it is meant; and
`total` is new with no outer name near it, which is rustc's `unused_variables` if anything,
not this lint's.

```voltaic
tally : &[i64] -> i64
tally xs =
  count = 0
  | xs.len! > 0 =
    counts = xs.len!
    print "{counts}"
    total = 3
  count
```
