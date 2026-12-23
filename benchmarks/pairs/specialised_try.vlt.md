# A template at `Result`

A template over `class Monad m`, specialised at `Result`. The class, the instance and the
template are erased; what reaches rustc is one private generic copy, `__vlt_both_result`,
whose `do` became `let a = ma?; let b = mb?;` because the instance is `statement` form and
the `do` is the copy's body tail. [Doc
103](<../../docs/103 - 105 - Specialised Classes.md>) is the design.

So the pair asserts that class, instance, template and `do` add nothing over the generic
helper written by hand: the `.rs` half defines that helper under the copy's name, and
`pair` calls it. The name matters because LLVM keeps an inlined callee's mangled symbol in
the caller's block labels.

The IR gate compares against that helper twin, not against `?` written flat in `pair`,
because against the flat twin the IR differs only by the inliner's alias-scope metadata;
compiled at `-O`, the flat twin (`benchmarks/flat/specialised_try.rs`) and this file's
output are identical machine code, which `zero_cost.rs` gates.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad (Result e)
  pure a = Ok a

  bind m f = f m?

both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)

pair : Result u32 String -> Result u32 String -> Result (u32, u32) String
pair x y = both x y
```
