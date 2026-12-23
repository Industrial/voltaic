# members_interp

A field named bare inside a string hole of a member means the field (#320): `{name.len ()}` reads self.name, `{count}` reads self.count.

```voltaic
data Tag
  name  String
  count u32

  label : String
  label = format! \-> "{name}:{count}:{name.len ()}"

  twice : String
  twice = format! \-> "{name}{name.len ()}"

main : ()
main =
  t = Tag {
    name = String::from "abc",
    count = 2,
  }
  println! \-> "{t.label ()} {t.twice ()}"
  ()
```
