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
    gap       = high - low
    low_local = gap + 1
    low_local + high

  doubled : u32
  doubled =
    total = (\high_local -> high_local * 2) low
    total + high

  pick : u32
  pick =
    | armed =
      return high
    low

  loud : u32
  loud =
    Some high_local = Some low else return 0
    high_local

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
