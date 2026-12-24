# const_fn_published

#521 (doc 140 §10.1, Q15): a published function never gets `const fn`, however pure, so
making it one later is not a semver promise taken silently. `twice` is `pub` and stays a
plain `fn`; the generated snapshot pins its spelling.

```voltaic
pub twice : u32 -> u32
twice n = n * 2

main =
  print "{(twice 21)}"
```
