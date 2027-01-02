# The removed `return`

`return` is removed in Voltaic 4 (#526), by the owner's ruling of 2026-12-28: a function's
value is its last expression, so an early exit is a ladder row whose value is the result.
`VLT0118`, and `voltaic migrate --only return` rewrites the ones in tail position.

```voltaic
doubled_first : Vec u32 -> u32
doubled_first xs =
  | xs.is_empty! =
    return 0
  xs[0] * 2
```
