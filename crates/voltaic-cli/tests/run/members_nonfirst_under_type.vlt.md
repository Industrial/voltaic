# members_nonfirst_under_type

Members whose receiver sat in the middle or last: the signature keeps the
order and the receiver stays implicit. Same Rust as members_nonfirst_twin.vlt.

```voltaic
data Counter
  value u32

  minus n = value - n

  plus : u32 -> u32
  plus n = value + n

  between : u32 -> u32 -> u32
  between low high = value + low + high

data Pair
  left  u32
  right u32

  combine : u32 -> u32
  combine extra = left + right + extra

main : ()
main =
  c = Counter {
    value = 9,
  }
  p = Pair {
    left = 1,
    right = 2,
  }
  println! \-> "{c.minus 1} {c.plus 2} {c.between 1 2} {p.combine 4}"
  ()
```
