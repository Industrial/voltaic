# The function types the `arrow_type` rewrite writes as arrows

Each function type below is spelled the Rust way, as 3.x wrote it: `impl Fn` and `fn` in a
signature's spine, a `fn` pointer in a field, a variant and inside brackets, a `dyn Fn` in a
box and an `impl FnOnce`. The rewrite writes each as the arrow of
[doc 141 §6](<../../../../../docs/141 - Names, Records and Declarations.md#65-the-migrator-rewrite>),
and the Rust it emits does not change.

```voltaic
data Op
  f    fn(t) -> t
  seed t

data Strategy
  = Fold fn(i32, i32) -> i32
  | Keep

apply : impl Fn(i32) -> i32 -> i32 -> i32
apply f x = f x

lifted : i32 -> (fn(i32) -> i32) -> i32
lifted x g = g x

boxed : Box (dyn Fn(u8) -> u8) -> u8
boxed b = b 3

once : impl FnOnce(u8) -> u8 -> u8
once g = g 4

twice : i32 -> i32
twice n = n * 2

main : ()
main =
  op = Op {
    f = twice,
    seed = 21,
  }
  println! \-> "{(apply twice 1)} {(lifted 4 twice)} {((op.f) op.seed)}"
  ()
```
