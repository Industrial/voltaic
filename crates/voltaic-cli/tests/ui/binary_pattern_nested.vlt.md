# A binary pattern nested inside another

A binary pattern is the whole pattern of a test. Inside a tuple its fields would have
nowhere to become `let`s.

```voltaic
first : (&[u8], u8) -> u8
first pair =
  | pair is (<<a:8, ..>>, _) =
    a
  | _ =
    0

main : ()
main =
  println! \-> "{(first (&[1], 2))}"
  ()
```
