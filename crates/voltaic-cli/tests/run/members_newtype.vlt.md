# members_newtype

Members under a newtype and a union (#320) lower to impl blocks like their receiver equations. The receiver-equation twin is members_newtype_twin.vlt; both emit the same Rust.

```voltaic
newtype Meters = Meters f64

  doubled : f64
  doubled = it.0 * 2.0

  plus : f64 -> f64
  plus n = it.0 + n

union Word
  whole  u32
  halves u16

  read : u32
  read = unsafe
    it.whole

  low : u16
  low = unsafe
    it.halves

main : ()
main =
  m = Meters 1.5
  w = Word {
    whole = 7,
  }
  println! \-> "{m.doubled ()} {m.plus 2.0} {w.read ()} {w.low ()}"
  ()
```
