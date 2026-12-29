# A file that does not compile, migrated

The broadcast's operand has no type Lattice can tell, so the file is refused with
`VLT0139` before it reaches Rust, as the `ui/` fixture it is modelled on is. Nothing can
hold `macro_call` to Rust here, so the gate holds it to the diagnostic instead: the
migrated file reports the same one at the same line.

```voltaic
main : ()
main =
  scaled = \xs -> xs .* 2
  println! \-> "{(scaled 1)}"
  ()
```
