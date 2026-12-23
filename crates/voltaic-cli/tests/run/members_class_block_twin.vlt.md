# members_class_block_twin

The receiver-equation twin of members_class_block.vlt: the same program, written the long way.

```voltaic
class Tally
  total : &Self -> i32
  bump : &Self -> i32 -> i32

  label : &Self -> i32
  label it = 0

data Counter
  value i32

total (it Counter) = it.value * 2

bump (it Counter) by = it.value + by

label (it Counter) = 7

main : ()
main =
  c = Counter {
    value = 4,
  }
  println! \-> "{(.total c)} {(.bump 3 c)} {(.label c)}"
  ()
```
