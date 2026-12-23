# members_generic_twin

The receiver-equation twin of members_generic.vlt: the same program, written the long way.

```voltaic
data Cursor
  text &'a str
  pos  usize

rest : &Self -> &str
rest (it Cursor<'a>) = it.text

at : &Self -> usize
at (it Cursor<'a>) = it.pos

data Holder
  item a

first : &Self -> &a
first (it Holder a) = &it.item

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
