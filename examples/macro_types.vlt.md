# Typed macro results

Lattice knows the result type of the standard macros whose result is fixed: `format!` is a
`String`, and `concat!` and `stringify!` are `&'static str`. A function that returns one
needs no signature. Each one below reaches a written type through `scaled`, as
`inferred.vlt.md` shows, and the macro supplies the result.

```voltaic
scaled : i32 -> i32
scaled n = n * 2

greeting n =
  m = scaled n
  format! \-> "hello {m}"

fixed n =
  _ = scaled n
  concat! \-> "a" \-> "b"

spelled n =
  _ = scaled n
  stringify! \-> n

main : ()
main =
  println! \-> "{greeting 3} {fixed 1} {spelled 1}"
  ()
```
