# A field bound twice

A field name binds once. The second `n` would silently shadow the first, because fields
become `let`s rather than pattern binders.

```voltaic
sum : &[u8] -> u8
sum bytes =
  | bytes is <<n:4, n:4, ..>> =
    n
  | _ =
    0

main : ()
main =
  println! \-> "{(sum (&[0x12]))}"
  ()
```
