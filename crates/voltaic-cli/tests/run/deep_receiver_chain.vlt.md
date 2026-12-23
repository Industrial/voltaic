# deep_receiver_chain

A receiver call chain five calls deep, written callers first.

Only `sixth` mutates `self`, so only `sixth`'s own body demands
`&mut self`. Every other member needs it because it calls the one below,
and Lattice learns that by raising each caller to its callee's receiver
mode until nothing changes (`raise_receivers`, plan 96 leaf 3).

Written callers first, one walk over the call edges raises one level of
the chain, so this chain needs five walks. A loop capped at four ended one
short and emitted `first` with `&self`, which rustc rejects as E0596.
Industrial/voltaic#162.

```voltaic
data Gauge
  value u32

  first =
    it.second ()
    ()

  second =
    it.third ()
    ()

  third =
    it.fourth ()
    ()

  fourth =
    it.fifth ()
    ()

  fifth =
    it.sixth ()
    ()

  sixth =
    value += 1
    ()

main : ()
main =
  mut g = Gauge {
    value = 41,
  }
  (&mut g).first ()
  println! \-> "{g.value}"
  ()
```
