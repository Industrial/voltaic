# A clock read as a no-argument call

`std::time::Instant::now ()` performs `io`, and so does `std::time::Instant::now!`: the
function's inferred effect row, and with it the sidecar, must not change when
`migrate4/bang_call` respells it.

```voltaic
elapsed : u128
elapsed =
  start = std::time::Instant::now ()
  start.elapsed ().as_nanos ()

main : ()
main =
  println! \-> "{elapsed () > 0}"
  ()
```
