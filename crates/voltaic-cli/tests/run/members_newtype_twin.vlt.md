# members_newtype_twin

Members under a newtype and a union (#320) lower to impl blocks like their receiver equations. The receiver-equation twin is members_newtype_twin.vlt; both emit the same Rust.

```voltaic
@repr transparent
data Meters f64

doubled : &Self -> f64
doubled (it Meters) = it.0 * 2.0

plus : &Self -> f64 -> f64
plus (it Meters) n = it.0 + n

rust """
  union Word {{
      whole: u32,
      halves: u16,
  }}
"""

read : &Self -> u32
read (it Word) = rust
  unsafe { self.whole }

low : &Self -> u16
low (it Word) = rust
  unsafe { self.halves }

main =
  m = Meters 1.5
  w = Word whole: 7
  print "{m.doubled!} {m.plus 2.0} {w.read!} {w.low!}"
```
