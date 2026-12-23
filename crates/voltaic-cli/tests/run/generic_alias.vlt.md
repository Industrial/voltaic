# generic_alias

#20 Q1: a generic type alias spells its parameters after the name,
`type Thunk v = ...`, the same way `data` does. It emits `type Thunk<V> = ...`.

```voltaic
type Pair a = (a, a)
type Thunk v = Box (dyn Fn() -> v)

swap : Pair u8 -> Pair u8
swap (a, b) = (b, a)

lazy : Thunk u8
lazy = Box::new $ \-> 42

main : ()
main =
  (x, y) = swap (1, 2)
  thunk  = lazy
  println! \-> "{x} {y} {thunk ()}"
  ()
```
