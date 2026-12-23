# members_class_block

A class implemented as a block nested under the type (#320): the lines under `Tally` are its members, with the fields in scope and `it` the receiver. The receiver-equation twin is members_class_block_twin.vlt; both emit the same Rust.

```voltaic
class Tally
  total : &Self -> i32
  bump : &Self -> i32 -> i32

  label : &Self -> i32
  label it = 0

data Counter
  value i32

  Tally
    total : i32
    total = value * 2

    bump : i32 -> i32
    bump by = value + by

    label : i32
    label = 7

main : ()
main =
  c = Counter {
    value = 4,
  }
  println! \-> "{(.total c)} {(.bump 3 c)} {(.label c)}"
  ()
```
