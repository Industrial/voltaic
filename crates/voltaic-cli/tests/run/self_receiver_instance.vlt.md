# self_receiver_instance

A receiver written as its type in an instance block of a foreign trait and in an inherent block (#320). The explicit-receiver twin is self_receiver_instance_twin.vlt; both emit the same Rust.

```voltaic
data Square
  side u32

instance std::fmt::Display Square
  fmt : &Self -> &mut std::fmt::Formatter<'_> -> std::fmt::Result
  fmt it f = write! \-> f \-> "square of {it.side}"

data Counter
  n u32

grow : &mut Self -> u32 -> ()
grow (it Counter) k =
  it.n += k
  ()

total : &Self -> u32
total (it Counter) = it.n

main : ()
main =
  s = Square {
    side = 2,
  }
  mut c = Counter {
    n = 1,
  }
  c.grow 2
  println! \-> "{s} {c.total ()}"
  ()
```
