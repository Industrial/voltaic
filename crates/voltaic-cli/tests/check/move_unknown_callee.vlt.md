# move_unknown_callee

#519's fallback (doc 141 §8.2): `keep` is defined in a `rust` block, so Voltaic cannot see
that it keeps its closure for `'static`, and the closure is not made `move`. It borrows
`k`, which rustc refuses as `E0373`; the help names the callee and the `@owned` that makes
the closure own `k`.

```voltaic
rust """
  fn keep(f: impl Fn() -> i32 + 'static) -> i32 {{ f() }}
"""

main =
  k = 3
  print "{(keep (-> k + 1))}"
```
