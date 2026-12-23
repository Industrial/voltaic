# A heap allocation in a const

A `String` lives on the heap, and a const cannot allocate one.

```voltaic
const EMPTY : usize = (String::new ()).len ()

main : ()
main =
  println! \-> "{EMPTY}"
  ()
```
