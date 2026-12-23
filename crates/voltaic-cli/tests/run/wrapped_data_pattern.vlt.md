# wrapped_data_pattern

Doc 115 §9 (#577): a pattern that names a data type over a type constructor
is respelled like a record literal, as the copy its scrutinee has, so
`User { name, .. }` over a `User Option` is `UserOption { name, .. }`.

```voltaic
data User
  name  (f String)
  email (f String)

describe : User Option -> String
describe draft =
  | draft is User { name = Some n, .. } = format! \-> "named {n}"
  | _                                   = "anonymous".to_string ()

count : User Vec -> usize
count many =
  User {
    name,
    ..
  } = many
  name.len ()

main : ()
main =
  draft : User Option = User {
    name = Some $ "Ada".to_string (),
    email = None,
  }
  println! \-> "{(describe draft)}"
  blank : User Option = User {
    name = None,
    email = None,
  }
  println! \-> "{(describe blank)}"
  many : User Vec = User {
    name = ["Ada".to_string ()].to_vec (),
    email = Vec::new (),
  }
  println! \-> "{(count many)}"
  ()
```
