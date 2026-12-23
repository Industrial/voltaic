# A wrapped record with an unresolved wrapper

A record of a data type over a type constructor is built as one of its copies, so its
wrapper must be fixed where it is built. Nothing here fixes it: no type is written for
`made`, and `Default::default` says nothing about the fields. `VLT0167` asks for the type
rather than guess one.

```voltaic
data User
  name  (f String)
  email (f String)

count : usize
count =
  made = User {
    name = Default::default (),
    email = Default::default (),
  }
  std::mem::size_of_val $ &made

main : ()
main =
  println! \-> "unreachable"
  ()
```
