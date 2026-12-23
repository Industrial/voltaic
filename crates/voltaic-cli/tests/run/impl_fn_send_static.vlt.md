# impl_fn_send_static

#254, run. An `impl Fn…` parameter with a `+ Send + 'static` tail, in a
block that keeps its header, declares only the method's own type variables:
`E` belongs to the impl and must not be declared again on the method.

```voltaic
data Effect
  value (Result a e)

@allow dead_code
instance (Effect a e)
  flat_map : Self -> impl FnOnce(a) -> Effect b e + Send + 'static -> Effect b e
  flat_map it f =
    | it.value is Ok v  = f v
    | it.value is Err x = Effect {
      value = Err x,
    }

main : ()
main =
  start : Effect u32 String = Effect {
    value = Ok 40,
  }
  next = start.flat_map (\n -> Effect {
    value = Ok $ n + 2,
  })
  println! \-> "{next.value | ?}"
  ()
```
