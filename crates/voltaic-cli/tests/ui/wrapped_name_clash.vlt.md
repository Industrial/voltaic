# A wrapped copy's name that clashes

`User Option` is the struct `UserOption`, named by joining the two names so it reads in
rustc's errors and in rustdoc. This file already declares a type of that name, and two
structs of one name are rustc's `E0428`, so `VLT0166` refuses the use that would make the
second one.

```voltaic
data User
  name  (f String)
  email (f String)

data UserOption
  name String

first : User Option -> Option String
first draft = draft.name

main : ()
main =
  println! \-> "unreachable"
  ()
```
