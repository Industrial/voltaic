# An error binder on an absent value

VLT0703: `else x -> body` binds an error, and an absent value has none.

```voltaic
first : &str -> Option u16
first text = Some 7

main : ()
main =
  println! \-> "{(first "a" else e -> 0)}"
  ()
```
