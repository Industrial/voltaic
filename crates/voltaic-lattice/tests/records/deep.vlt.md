# Deep

A program for `records.rs`, which solves it with Lattice and checks the case its name gives: deep. The test concerns how a record literal gets the type of its `data` declaration.

```voltaic
class Functor f
  fmap : (a -> b) -> f a -> f b

data Named
  label String

data Pair
  first  a
  second a
  count  u32

punned label = Named {
  label,
}

paired flag = Pair {
  first = flag,
  second = true,
  count = 2,
}

updated base = base {
  label = "x".to_string (),
}

foreign x = Elsewhere {
  value = x,
}
```
