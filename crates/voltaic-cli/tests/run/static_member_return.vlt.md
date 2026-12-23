# static_member_return

Issue 582: a member that writes `&'static str` keeps `'static` in the
generated signature, so its result outlives the receiver at the caller.

```voltaic
data Cat
  tag u8

  name : &'static str
  name = "cat"

label : u8 -> &'static str
label tag =
  cat = Cat {
    tag,
  }
  cat.name ()

main : ()
main =
  println! \-> "{(label 1)}"
  ()
```
