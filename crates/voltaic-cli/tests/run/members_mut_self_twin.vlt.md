# members_mut_self_twin

The receiver-equation twin of members_mut_self.vlt (#320): `mut Self` first in the signature, the receiver named `it`; both emit the same Rust.

```voltaic
data Tally
  n u32

bumped : mut Self -> u32 -> Self
bumped (it Tally) k =
  it.n += k
  it

first : &Self -> &u32
first (it Tally) = &it.n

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
