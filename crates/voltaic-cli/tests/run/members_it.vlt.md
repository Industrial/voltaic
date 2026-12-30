# members_it

`it` is the whole receiver inside a member (#320): it lowers to `self`, reaches a field a local hides and can be passed on. The receiver-equation twin is members_it_twin.vlt; both emit the same Rust.

```voltaic
data Counter
  value i32

  shifted : i32 -> i32
  shifted value_local = value + value_local

  scored : &Self -> i32
  scored = weigh it

  looped : i32
  looped =
    each = 3
    each += value
    each

weigh : &Counter -> i32
weigh c = c.value * 2

main =
  c = Counter value: 4
  print "{c.shifted 5} {c.scored!} {c.looped!}"
```
