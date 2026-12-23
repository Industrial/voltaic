# A class over two-argument constructors

A class over two-argument constructors, `class Bifunctor p`, with `p` applied as `p a c`.
Its instance for `Result` is not a lowering oracle but a body: the specialiser copies
`bimap` once per constructor it is called at, as `__vlt_bimap_result`, and erases the
class and the instance.

The `.rs` half hand-writes that copy under its own name and calls it, and the IR gate
asserts the class and instance add nothing over it. What a Rust author writes with no
helper at all, `r.map(f).map_err(g)`, is the flat twin
(`benchmarks/flat/specialised_bifunctor.rs`): against it the IR differs only by the
inliner's alias-scope metadata and block labels, and the machine code is identical, which
`zero_cost.rs` gates.

```voltaic
class Bifunctor p
  bimap : (a -> b) -> (c -> d) -> p a c -> p b d

instance Bifunctor Result
  bimap f _g (Ok a)  = Ok $ f a
  bimap _f g (Err e) = Err $ g e

widened : Result u32 String -> Result u64 usize
widened r = bimap (\a -> u64::from a + 1) (\e -> e.len ()) r
```
