# members_newtype

Members under a newtype (#320) lower, and a union's, declared in a `rust` block since #524, are receiver equations to impl blocks like their receiver equations. The receiver-equation twin is members_newtype_twin.vlt; both emit the same Rust.

```voltaic
@repr transparent
data Meters f64

  doubled : f64
  doubled = it.0 * 2.0

  plus : f64 -> f64
  plus n = it.0 + n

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
