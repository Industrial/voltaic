# Inferred signatures of methods

Receiver equations on `Point` and free functions that lean on them, written without signatures. `session.rs` checks the signature hints the server shows for each and that a signed definition gets none.

```voltaic
pub data Point
  x f64
  y f64

pub depth (it Point) = it.y

pub(crate) across (it Point) = it.x

label : &Point -> f64
label p = p.x

pub shown p = label p

scaled : u64 -> u64
scaled n = n * 2

pub applied n = scaled n

main : ()
main =
  p = Point {
    x = 1.0,
    y = 2.0,
  }
  println! \-> "{(shown (&p))} {(.depth p)} {(.across p)} {(applied 3)}"
  ()
```
