# members_scope_twin

Receiver equations for members_scope.vlt.

```voltaic
data Gauge
  low   u32
  high  u32
  armed bool

span : &Self -> u32
span (it Gauge) =
  gap = it.high - it.low
  low = gap + 1
  low + it.high

doubled : &Self -> u32
doubled (it Gauge) =
  total = (high -> high * 2) it.low
  total + it.high

pick : &Self -> u32
pick (it Gauge) =
  | it.armed = it.high
  | _        = it.low

loud : &Self -> u32
loud (it Gauge) =
  | Some it.low is Some high = high
  | _                        = 0

main =
  g = Gauge low: 3 high: 10 armed: true
  h = Gauge low: 3 high: 10 armed: false
  print "{g.span!} {g.doubled!} {g.pick!} {h.pick!} {g.loud!}"
```
