# A closure bound with a lifetime

The shape of `tests/run/effect_instance.vlt.md`'s `flat_map` (#523): a closure bound whose
result is a type application, with `Send` and `'static` beside it. The lifetime bound goes
in the signature's `where`, `f: 'static`, since a clause entry is a trait. The clause
synthesizes the parameters in the order the spine meets them, `F` before `B`, where `given`
wrote `B` first; `flat_map` is private and no call names its parameters, so the order is
not observable and the gate holds the Rust to the bounds and the order hoisted.

```voltaic
data Effect
  value (Result a e)

flat_map : given <B, F: FnOnce(A) -> Effect<B, E> + Send + 'static> Self -> F -> Effect B E
flat_map (it Effect a e) f =
  | it.value is Ok v  = f v
  | it.value is Err x = Effect
    value: Err x

main =
  start : Effect u32 String = Effect
    value: Ok 40
  done = start.flat_map (n -> Effect value: Ok $ n + 2)
  print "{done.value | ?}"
```
