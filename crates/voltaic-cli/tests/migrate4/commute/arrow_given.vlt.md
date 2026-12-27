# A bound holding `Fn(…)`

`arrow_type` before `given` ([doc 141 §10](<../../../../../docs/141 - Names, Records and Declarations.md#10-order-and-commutation-within-this-area>)):
the bound is to be respelled once. It is, whichever runs first: `arrow_type` respells types,
not bounds, so it leaves the `Fn(i32) -> i32` in the `given` list alone, and `given` writes
it as the constraint `Fn (i32 -> i32) f =>` itself.

```voltaic
apply : given <F: Fn(i32) -> i32> F -> i32 -> i32
apply f x = f x

main : ()
main =
  print "{(apply (\x -> x + 1) 2)}"
  ()
```
