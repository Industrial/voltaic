# A plain `do` with no instance

A plain `do` — no `.method` after it — binds through an instance of a specialised class.
The rows here are `Vec`s. The prelude gives every program `Monad` with instances for
`Option` and `Result` (Industrial/voltaic#850), and none for `Vec`, so nothing supplies
the bind, and `VLT0130` refuses rather than guesses: the sibling of `VLT0128`, where
Voltaic cannot compute what to write either.

Before the prelude this file's rows were `Option`s; that program now builds.

```voltaic
both : Vec u8 -> Vec u8 -> Vec (u8, u8)
both ma mb = do
  a <- ma
  b <- mb
  vec! \-> (a, b)

main : ()
main =
  println! \-> "{(both (vec! \-> 1) (vec! \-> 2)) | ?}"
  ()
```
