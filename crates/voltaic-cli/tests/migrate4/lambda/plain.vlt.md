# Backslashes deleted

The `lambda` rewrite deletes the backslash of every lambda: a plain one, a nullary one, a
curried one, a `move` one and one inside an interpolation. A typed parameter is bracketed
with its type. The Rust is byte-identical.

```voltaic
main : ()
main =
  xs              = [1u32, 2, 3]
  doubled : Vec u32 = (xs.iter ().map (\x -> x * 2)).collect ()
  factory         = (\-> 42u32)
  curried         = \a -> \b -> a + b
  n               = 5u32
  moved           = move \x -> x + n
  ascii           = "abc".chars ().all (\c : char -> c.is_ascii ())
  print "{doubled | ?} {(factory ())} {((curried 1u32) 2)} {(moved 1)} {ascii} {(xs.iter ().any (\x -> *x > 2))}"
  ()
```
