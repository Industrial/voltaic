# Ranged integers

`data Percent = 0..=100` declares a newtype over the smallest integer that holds the
range, here `u8`, and a type written after the range picks the representation instead. A
literal is checked against the range where it is written; any other value enters through
the generated `new`, which returns `None` outside it. `get` and `From` read the value
back. [Doc 111](<../docs/111 - 113 - Ranged Integers.md>) is the design.

```voltaic
data Percent = 0..=100

pub data Port = 1..=65535 u16

data Offset = -12..=14

progress : Percent -> String
progress p = format! \-> "{(p.get ())}%"

main : ()
main =
  done : Percent = 100
  println! \-> "{(progress done)}"
  half = Percent::new 50
  println! \-> "{(half.is_some ())}"
  beyond = Percent::new 101
  println! \-> "{(beyond.is_none ())}"
  http : Port = 8080
  println! \-> "{(u16::from http)}"
  zone : Offset = -5
  println! \-> "{(zone.get ())}"
  ()
```
