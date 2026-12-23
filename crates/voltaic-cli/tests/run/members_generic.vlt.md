# members_generic

Members under a data block inherit its lifetimes and type parameters (#320): each lowers to the receiver equation of members_generic_twin.vlt, and both emit the same Rust.

```voltaic
data Cursor
  text &'a str
  pos  usize

  rest : &str
  rest = text

  at : usize
  at = pos

data Holder
  item a

  first : &a
  first = &item

main : ()
main =
  c = Cursor {
    text = "hello",
    pos = 2,
  }
  println! \-> "{c.rest ()} {c.at ()}"
  h = Holder {
    item = 7,
  }
  println! \-> "{h.first ()}"
  ()
```
