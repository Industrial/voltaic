# An open record field of the wrong type

The field must also have the type the record type names.

```voltaic
data User
  name String
  age  u32

years : &{ age u64 .. } -> u64
years r = r.age

main : ()
main =
  u = User {
    name = "Ada".to_string (),
    age = 36,
  }
  println! \-> "{(years (&u))}"
  ()
```
