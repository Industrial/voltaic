# members_scope

Members under a brace-free data (#320): a bare field name is the field until a local binds it, and a field read in a ladder condition resolves.
members_scope_twin.vlt is the same program as receiver equations and must print the same.

```voltaic
data Gauge
  low   u32
  high  u32
  armed bool

  span : u32
  span =
    gap = high - it.low
    low = gap + 1
    low + high

  doubled : u32
  doubled =
    total = (\high -> high * 2) low
    total + it.high

  pick : u32
  pick =
    | armed =
      return high
    low

  loud : u32
  loud =
    Some high = Some low else return 0
    high

main : ()
main =
  g = Gauge {
    low = 3,
    high = 10,
    armed = true,
  }
  h = Gauge {
    low = 3,
    high = 10,
    armed = false,
  }
  println! \-> "{g.span ()} {g.doubled ()} {g.pick ()} {h.pick ()} {g.loud ()}"
  ()
```
