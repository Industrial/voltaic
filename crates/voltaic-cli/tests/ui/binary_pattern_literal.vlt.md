# A literal field no slice pattern can test

A literal field lowers to a pattern or not at all. `5:4` sits in the low bits of its byte,
which no slice pattern can test without a guard, and a guard would hide the test from
rustc's coverage check.

```voltaic
five : &[u8] -> bool
five bytes =
  | bytes is <<_:4, 5:4, ..>> =
    true
  | _ =
    false

main : ()
main =
  println! \-> "{(five (&[0x45]))}"
  ()
```
