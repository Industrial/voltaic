# An instance of a class reached by a path

`dotted` before `headers`: `dotted` respells every `::` it can see, and `headers` deletes
the word `instance` where the header stands (#523). Run the other way, `headers` leaves the
header `std::fmt::Display Meters` and `dotted` then respells it, so either order writes the
same text and the migrated file holds no `::`, which the compiler refuses.

```voltaic
data Meters
  value f64

instance std::fmt::Display Meters
  fmt : &Self -> &mut std::fmt::Formatter '_ -> std::fmt::Result
  fmt it f = write! \-> f \-> "{it.value} m"

main =
  print "{(Meters value: 1.5)}"
```
