# plain_records

A record literal of a `data` type declared in the file has that type, and
each field's value meets the field's declared type.

Industrial/voltaic#216, found by #214. A record literal gave a fresh hole and
its fields were never walked, so `labelled`, `paired`, `circle`, `square`,
`boxed`, `respread` and `rebuilt` each reached holes and the build refused them with
"cannot infer a signature". rustc compiling and running the result is the
arbiter that the signatures Lattice now writes are the right ones.

```voltaic
data Named
  label String

data Pair
  first  a
  second a
  count  u32

data Shape
  = Circle
    radius f64
  | Rect
    w f64
    h f64

data Outer
  inner Named
  size  u32

labelled label = Named {
  label,
}

paired flag = Pair {
  first = flag,
  second = true,
  count = 2,
}

circle r = Circle {
  radius = r,
}

square w = Shape::Rect {
  w,
  h = w,
}

boxed label = Outer {
  inner = Named {
    label,
  },
  size = 3,
}

respread base = Outer {
  size = 1,
  ...base
}

rebuilt label =
  first = Outer {
    inner = Named {
      label,
    },
    size = 1,
  }
  first {
    size = 2,
  }

area : &Shape -> f64
area s =
  | s is Circle { radius } = 3.0 * radius
  | s is Rect { w, h }     = w * h

main : ()
main =
  named = labelled $ "a".to_string ()
  println! \-> "{named.label}"
  pair = paired false
  println! \-> "{pair.first} {pair.second} {pair.count}"
  println! \-> "{(area (&circle 1.5))} {(area (&square 2.0))}"
  spread = respread $ boxed $ "b".to_string ()
  println! \-> "{spread.inner.label} {spread.size}"
  updated = rebuilt $ "c".to_string ()
  println! \-> "{updated.inner.label} {updated.size}"
  ()
```
