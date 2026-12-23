# ladder_field_value

Issue 596: a ladder is a record literal's field value, and the next field
after it is not read as a second `=` in the ladder's last row.

```voltaic
data P
  a i32
  b i32

main : ()
main =
  n = 3
  p = P {
    a =
      | n > 1 = 1
      | _     = 2,
    b = 4,
  }
  x = p.a
  y = p.b
  println! \-> "{x} {y}"
  ()
```
