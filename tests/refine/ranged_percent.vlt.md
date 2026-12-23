# A ranged integer's bounds

A ranged integer's bounds are a hypothesis. A `Percent` parameter is known to be within
`0..=100`, so `boost` calls the refined `scaled` with `p.get ()` and nothing else to prove
it. On the `Some` branch of `Percent::new` the same holds of the binder, so `parsed` needs
no second check either. `Percent` is declared once, as a range; `new` is the one place a
value is checked at run time.

```voltaic
data Percent = 0..=100

scaled : u8 -> u32
scaled (n where n <= 100) = u32::from n * 3

boost : Percent -> u32
boost p = scaled $ p.get ()

parsed : u8 -> u32
parsed raw =
  | Percent::new raw is Some p = scaled $ p.get ()
  | _                          = 0

main : ()
main =
  full : Percent = 100
  println! \-> "boost: {(boost full)}"
  println! \-> "40: {(parsed 40)}"
  println! \-> "200: {(parsed 200)}"
  ()
```
