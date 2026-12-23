# An effect handler with state

A handler with state. `Tally`'s operation takes `&mut Self`, so the capability is threaded
as `&mut impl Tally`, and `with counter` lends the local in place rather than moving it,
so `counted` reads its total after the scope. The `.rs` half passes `&mut counter` by
hand.

```voltaic
class Tally
  bump : &mut Self -> u32 -> ()

data Counter
  total u32

bump (c Counter) n =
  c.total += n
  ()

visit : u32 -> ()
visit n =
  bump n
  bump 1
  ()

pub counted : u32 -> u32
counted n =
  mut counter = Counter {
    total = 0,
  }
  with counter
    visit n
    ()
  counter.total
```
