# Falling back with `else`

`e else v` is the value inside `e`, or `v` when `e` has none. The program prints
three words, and a fallback that took the wrong side would print a different one, so
its `.stdout` is the check.

```voltaic
main : ()
main =
  println! \-> "{(some_str () else "anonymous")}"

  println! \-> "{(none_str () else "anonymous")}"

  println! \-> "{(none_str () else expensive ())}"
  ()
```

The first line has a value and prints it. The second has none and prints the
fallback. The third shows that the fallback can be a call, and that it is lazy: a
fallback that is not a literal, a path or a plain name lowers to
`unwrap_or_else(|| …)`, so `expensive ()` runs only when the value is absent.

A function of no arguments is called with the unit expression, `none_str ()`:
juxtaposition needs something to juxtapose, and a lone `()` is the empty argument
list.

```voltaic
some_str : Option (&'static str)
some_str = Some "found"

none_str : Option (&'static str)
none_str = None

expensive : &'static str
expensive = "computed"
```
