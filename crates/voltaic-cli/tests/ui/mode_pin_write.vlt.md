# A mode pin broken by a write

A written mode is a pin, and a use that needs more than the pin allows has no mode
assignment that satisfies both. `bump` writes `&self` and then writes through it.
`VLT0601` names the pin and the write, rather than emitting Rust that rustc rejects as
`E0594`, and it never copies the counter to make the pin hold.

```voltaic
data Counter
  value u32


bump : &Self -> ()
bump (it Counter) =
  it.value += 1
  ()

main : ()
main =
  mut c = Counter {
    value = 1,
  }
  (&c).bump ()
  println! \-> "{c.value}"
  ()
```
