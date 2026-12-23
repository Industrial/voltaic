# label_in_hole

#648. A string hole labels an argument the way any other call does: the
label is checked against the callee's parameter and erased.

```voltaic
clamp_to : i32 -> i32 -> i32 -> i32
clamp_to low high value = (value.max low).min high

main : ()
main =
  outside = clamp_to low: 0 high: 10 value: 15
  print "{outside}"
  print "{clamp_to low: 0 high: 10 value: 15}"
  print "{clamp_to 0 high: 10 (-4)} and {clamp_to low: 2 3 value: 9 | >4}"
  ()
```
