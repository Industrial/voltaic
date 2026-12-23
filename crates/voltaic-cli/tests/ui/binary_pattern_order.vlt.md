# An unknown byte order

After a field's width, `/` is followed by its byte order, `le` or `be`. Erlang's other
type specifiers are not read.

```voltaic
length : &[u8] -> u16
length bytes =
  | bytes is <<n:16/little, ..>> =
    n
  | _ =
    0

main : ()
main =
  println! \-> "{(length (&[0x45, 0x01]))}"
  ()
```
