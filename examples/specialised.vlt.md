# Specialised classes

A class over a type constructor, `class Monad m`, whose instances say in an attribute how
their bind is written in Rust, and templates that are copied once per constructor they are
called at. No trait, no `dyn` and no class reaches the generated Rust: every `do` below is
the `?` statements, closure chain or plain calls a Rust author would write by hand.
[Doc 103](<../docs/103 - 105 - Specialised Classes.md>) is the design.

The four instances choose four lowerings. `@voltaic::lowering statement` makes each row
`let a = row?;`. `closure` nests one `.and_then(move |a| …)` per row. On `Iterator`,
`m<x>` is `impl Iterator<Item = X>`, and `repeated` says the continuation runs once per
element. `parameter` never builds a `Counter` value: a function returning one takes the
state as its last parameter instead.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

@voltaic::lowering closure
instance Monad (Result e)
  pure a = Ok a

  bind m f = m.and_then f

@voltaic::lowering closure repeated
instance Monad Iterator
  pure a = std::iter::once a

  bind m f = m.flat_map f

@voltaic::lowering parameter mut
instance Monad (Counter s)
  pure a = a

  bind m f = f m
```

A template: it is copied as `__vlt_both_option` and `__vlt_both_result`, one per
constructor it is called at.

```voltaic
both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)

paired : Option u8 -> Option char -> Option (u8, char)
paired x y = both x y

checked : Result u8 String -> Result u8 String -> Result (u8, u8) String
checked x y = both x y
```

A comprehension's generator takes its source's element type, so `x` is an `Option u8` and
`both x x` is the `Option` copy.

```voltaic
doubled : Vec (Option u8) -> Vec (Option (u8, u8))
doubled xs = [both x x | x in xs]

pairs : u32 -> impl Iterator<Item = (u32, u32)>
pairs n = do
  a <- 1..n
  b <- 0..a
  pure (a, b)

pair_list : u32 -> Vec (u32, u32)
pair_list n = (pairs n).collect ()

tick : Counter u32 u32
tick = \count ->
  *count += 1
  *count

twice : Counter (u32, u32) u32
twice = do
  a <- tick
  b <- tick
  pure (a, b)

main : ()
main =
  println! \-> "{(paired (Some 1) (Some 'x')) | ?}"
  println! \-> "{(paired (Some 1) None) | ?}"
  println! \-> "{(checked (Ok 1) (Err ("no".to_string ()))) | ?}"
  println! \-> "{(doubled (vec! \-> Some 1 \-> None)) | ?}"
  println! \-> "{(pair_list 3) | ?}"
  mut count = 0
  println! \-> "{(twice (&mut count)) | ?}"
  ()
```
