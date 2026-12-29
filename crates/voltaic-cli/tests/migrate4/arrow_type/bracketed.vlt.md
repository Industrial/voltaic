# Function types that keep their brackets, and Rust left alone

A trait object written inside the brackets of a type application, `Box (dyn Fn() -> u8)`,
keeps them: `dyn (() -> u8)` is one argument only inside them. And a `rust` block is Rust,
whose `impl Fn() -> i32` the rewrite leaves as it is, however many lines the block spans.

```voltaic
force : Box (dyn Fn() -> u8) -> u8
force f = f ()

data Pipeline
  steps (Vec (Box (dyn Fn(u8) -> u8)))

rust """
  fn keep(f: impl Fn() -> i32 + 'static) -> i32 {{ f() }}
"""

run : Pipeline -> u8 -> u8
run p x = p.steps.iter ().fold x (\acc f -> f acc)
```
