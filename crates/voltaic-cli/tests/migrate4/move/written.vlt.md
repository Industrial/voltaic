# `move` the `move` rewrite deletes, and one it keeps

[Doc 141 §8.4](<../../../../../docs/140 - 141 - What Is Implicit.md#84-the-migrator>): the
`move` written on the closure `adder` returns goes, because #519 infers it: the closure
escapes as an `impl Fn` and only reads `n`. The `move` on the closure handed to `keep`
stays: `keep` is defined in a `rust` block, so Voltaic cannot see that it keeps the
closure, and deleting the `move` would change the Rust.

```voltaic
rust """
  fn keep(f: impl Fn() -> i32 + 'static) -> i32 {{ f() }}
"""

adder : i32 -> impl Fn(i32) -> i32
adder n = move \x -> x + n

main =
  k = 3
  print "{((adder 2) 3)} {(keep $ move \-> k + 1)}"
```
