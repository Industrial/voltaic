# The removed `instance` header

The `instance` header is removed in Voltaic 4 (#523): an instance is a class block without
the word, here `Shape Square`, anywhere in the file, or `Shape` under `data Square`.
`VLT0118`, and `voltaic migrate --only headers` removes it.

```voltaic
data Square
  side f64


class Shape
  area : &Self -> f64

instance Shape Square
  area it = it.side * it.side

main : ()
main =
  s = Square side: 2.0
  print "{(.area s)}"
  ()
```
