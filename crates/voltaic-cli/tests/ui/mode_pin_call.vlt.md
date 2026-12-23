# A mode pin broken by a call

A receiver's mode is a fixed point over the call graph, so a pin can be broken by a call
as well as by a write. `twice` writes `&self` and calls `bump`, whose body needs `&mut
self`. `VLT0601` names the pin and the call, where rustc would answer `E0596` against the
generated Rust.

```voltaic
data Counter
  value u32


bump : &mut Self -> ()
bump (it Counter) =
  it.value += 1
  ()

twice : &Self -> ()
twice (it Counter) =
  it.bump ()
  it.bump ()
  ()

main : ()
main =
  mut c = Counter {
    value = 1,
  }
  (&c).twice ()
  println! \-> "{c.value}"
  ()
```
