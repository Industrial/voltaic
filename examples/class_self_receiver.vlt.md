# Receivers in a class

A class declaration writes a method's receiver as its type: `Self`, `&Self` or
`&mut Self`, which lower to `self`, `&self` and `&mut self` in the trait. Only the first
parameter is a receiver.

```voltaic
class Counter
  total : &Self -> u32
  bump : &mut Self -> u32 -> ()

data Tally
  n u32

  Counter
    total : u32
    total = n

    bump : u32 -> ()
    bump k =
      n += k
      ()

main : ()
main =
  mut t = Tally {
    n = 1,
  }
  t.bump 2
  println! \-> "{t.total ()}"
  ()
```
