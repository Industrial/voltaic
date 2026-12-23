# dollar_on_a_path_call

#558, run. A final argument written with `$` is the last argument of one
call, also when the callee is a path whose arity the file cannot see: a
function of another crate or of a module with no sidecar. It is
`std::cmp::max(3, 9)` and not `std::cmp::max(3)(9)`.

```voltaic
main : ()
main =
  larger  = std::cmp::max 3u32 $ 9u32
  smaller = std::cmp::min 3u32 $ 9u32
  println! \-> "{larger} {smaller}"
  ()
```
