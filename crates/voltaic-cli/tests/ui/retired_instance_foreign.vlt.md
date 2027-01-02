# The removed `instance` header on a foreign trait

A foreign trait kept the `instance` header in 3.x. Voltaic 4 writes its block without the
word too, `std.fmt.Display Square` at the top level or `std.fmt.Display` under
`data Square` (#523). `VLT0118`.

```voltaic
data Square
  side f64

instance std.fmt.Display Square
  fmt : &Self -> &mut std.fmt.Formatter '_ -> std.fmt.Result
  fmt it f = write f "square of {it.side}"

main =
  print "{(Square side: 2.0)}"
```
