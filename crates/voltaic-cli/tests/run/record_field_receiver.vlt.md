# record_field_receiver

A `&mut self` call inside a record literal's field raises the receiver.

Industrial/voltaic#214. `infer_mode`'s `collect_calls` had no arm for a
record literal, so `self.bump ()` inside `Pair { left = … }` was never
recorded and `in_record` was emitted with `&self`, which rustc rejects as
E0596. `in_record` has no signature: its `&mut self` is inferred. A punned
field (`Named { label }`) was skipped by the same arm's other walk; that half
changes a published mode, not the emitted Rust, so it is pinned by
`crates/voltaic-lattice/tests/modes.rs` rather than here.

```voltaic
data Counter
  value u32

  bump =
    value += 1
    value

  in_record = total (Pair {
    left = it.bump (),
    right = 1,
  })

data Pair
  left  u32
  right u32

total : Pair -> u32
total p = p.left + p.right

main : ()
main =
  mut c = Counter {
    value = 1,
  }
  println! \-> "{(&mut c).in_record ()}"
  println! \-> "{(&mut c).in_record ()}"
  ()
```
