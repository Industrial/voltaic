# A published function over an owned open record

A body that moves a field out of a record it owns is copied once per record, and a copy
has no single name another file could import.

```voltaic
data User
  name String

pub into_name : { name String .. } -> String
into_name r = r.name

main : ()
main =
  u = User {
    name = "Ada".to_string (),
  }
  println! \-> "{(into_name u)}"
  ()
```
