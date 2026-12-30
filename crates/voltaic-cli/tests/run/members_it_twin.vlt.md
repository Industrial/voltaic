# members_it_twin

The receiver-equation twin of members_it.vlt: the same program, written the long way.

```voltaic
data Counter
  value i32

shifted : &Self -> i32 -> i32
shifted (it Counter) value_local = it.value + value_local

scored : &Self -> i32
scored (it Counter) = weigh it

looped : &Self -> i32
looped (c Counter) =
  each = 3
  each += c.value
  each

weigh : &Counter -> i32
weigh c = c.value * 2

main =
  c = Counter value: 4
  print "{c.shifted 5} {c.scored!} {c.looped!}"
```
