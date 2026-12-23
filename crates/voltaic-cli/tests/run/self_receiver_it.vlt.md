# self_receiver_it

`it` is the receiver in every receiver position (#320): an instance block of a foreign trait, a class default method and a receiver head. The twin is self_receiver_it_twin.vlt; both emit the same Rust.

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

class Named
  name : &Self -> String

  shout : &Self -> String
  shout it = it.name ().to_uppercase ()

name : &Self -> String
name (it Counter) = format! \-> "counter{it.n}"

main : ()
main =
  s = Square {
    side = 2,
  }
  mut c = Counter {
    n = 1,
  }
  c.grow 2
  println! \-> "{s} {c.n} {c.shout ()}"
  ()
```
