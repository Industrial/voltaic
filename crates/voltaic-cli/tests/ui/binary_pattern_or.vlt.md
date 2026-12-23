# Two binary layouts in one or-pattern

Two layouts are two rows, not one `or` pattern, because each binds its fields from
different bytes.

```voltaic
low : &[u8] -> u8
low bytes =
  | bytes is <<0:4, n:4, ..>> or <<1:4, n:4, ..>> =
    n
  | _ =
    0

main : ()
main =
  println! \-> "{(low (&[0x07]))}"
  ()
```
