# broadcast_unequal_arrays

#146: two arrays of different lengths. Voltaic does not compare the lengths
itself: the lowering puts both arrays in one `[&a, &b]`, so rustc's own
mismatched-types error refuses it, reported against the `.+` here.

The broadcast is on line 7, column 14.

```voltaic
uneven : [i32; 3] -> [i32; 4] -> [i32; 3]
uneven a b = a .+ b

main : ()
main =
  sums = uneven ([1, 2, 3]) ([1, 2, 3, 4])
  println! \-> "{sums | ?}"
  ()
```
