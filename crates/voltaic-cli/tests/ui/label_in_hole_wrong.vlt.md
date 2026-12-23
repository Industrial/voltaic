# A wrong label inside a string hole

A label in a string hole is checked like one outside it.

```voltaic
clamp_to : i32 -> i32 -> i32 -> i32
clamp_to low high value = (value.max low).min high

main : ()
main =
  print "{clamp_to low: 0 top: 10 value: 15}"
  ()
```
