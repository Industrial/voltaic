# One wrapped type in two spellings

A copy is named for the last segment of its wrapper's path, so `User Option` and `User
option::Option` both spell `UserOption`. Rust takes one type of a name, and `VLT0166`
refuses the second use rather than rename a struct the author reads.

```voltaic
data User
  name  (f String)
  email (f String)

first : User Option -> Option String
first draft = draft.name

second : User option::Option -> Option String
second draft = draft.email

main : ()
main =
  println! \-> "unreachable"
  ()
```
