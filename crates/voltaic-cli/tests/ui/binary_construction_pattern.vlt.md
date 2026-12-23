# A pattern's spelling in a construction

`_` and `rest @ ..` are a binary pattern's spellings. A construction writes every bit, so
`_` has no value to write, and its tail is the value itself, with no `@ ..`.

```voltaic
framed : u8 -> &[u8] -> Vec u8
framed kind payload = <<_:4, kind:4, payload @ ..>>

main : ()
main =
  println! \-> "{(framed 1 (&[2])) | ?}"
  ()
```
