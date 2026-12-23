# members_mut_self

A receiver taken by value and rebound mutably is written as its type, `mut Self` (#320). The twin is members_mut_self_twin.vlt, a receiver equation; both emit the same Rust.

```voltaic
data Tally
  n u32

  bumped : mut Self -> u32 -> Self
  bumped k =
    n += k
    it

  first : &u32
  first = &n

main : ()
main =
  t = Tally {
    n = 1,
  }
  u    = t.bumped 2
  head = u.first ()
  println! \-> "{u.n} {head}"
  ()
```
