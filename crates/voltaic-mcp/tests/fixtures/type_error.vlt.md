# type_error

Parses and lowers; **rustc** rejects it with `E0308`.

The point of the fixture is that the diagnostic is *rustc's and not Voltaic's*.
AGENTS.md: every check rustc can make, rustc makes — Voltaic has no type
checker — so `voltaic_check`'s value is reporting a foreign code against the
`.vlt`, and a fixture carrying an `VLT` code would not exercise that at all.

The first attempt did exactly that. `let n : u32 = "not a number"` came back
`VLT0101`, Voltaic's own, which looked like a type error and was not one.

```voltaic
double : u32 -> u32
double n = n * 2

main : ()
main =
  println! \-> "{(double "two")}"
  ()
```
