# members_nonfirst_twin

Receivers that are not the first parameter, written as receiver equations;
members_nonfirst_under_type.vlt is the same program as members.

```voltaic
data Counter
  value u32

minus n (it Counter) = it.value - n

plus : &Self -> u32 -> u32
plus (it Counter) n = it.value + n

between low (it Counter) high = it.value + low + high

data Pair
  left  u32
  right u32

combine extra (it Pair) = it.left + it.right + extra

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
