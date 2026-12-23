# A tail that is not last

Only the last element of a binary construction may go without a width, and it is the tail
whose bytes are appended. A tail written first is refused, since the fields after it would
have no place in the bytes.

```voltaic
framed : u8 -> &[u8] -> Vec u8
framed kind payload = <<payload, kind:8>>

main : ()
main =
  println! \-> "{(framed 1 (&[2])) | ?}"
  ()
```
