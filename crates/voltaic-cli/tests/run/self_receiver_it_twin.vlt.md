# self_receiver_it_twin

The explicit-receiver twin of self_receiver_it.vlt: the same program, written with `self`.

```voltaic
data Square
  side u32

  std::fmt::Display
    fmt : &Self -> &mut std.fmt.Formatter<'_> -> std.fmt.Result
    fmt it f = write f "square of {it.side}"

data Counter
  n u32

grow : &mut Self -> u32 -> ()
grow (it Counter) k =
  it.n += k

class Named
  name : &Self -> String

  shout : &Self -> String
  shout it = it.name!.to_uppercase!

name : &Self -> String
name (it Counter) = format "counter{it.n}"

main =
  s = Square side: 2
  c = Counter n: 1
  c.grow 2
  print "{s} {c.n} {c.shout!}"
```
