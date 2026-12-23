# A plain `do` with no instance

A plain `do` — no `.method` after it — binds through an instance of a specialised class.
The rows here are `Option`s, but this file declares no class and no instance, so nothing
supplies the bind, and `VLT0130` refuses rather than guesses: the sibling of `VLT0128`,
where Voltaic cannot compute what to write either.

`do .and_then` with the same rows names its bind and builds today.

```voltaic
both : Option u8 -> Option u8 -> Option (u8, u8)
both ma mb = do
  a <- ma
  b <- mb
  Some (a, b)

main : ()
main =
  println! \-> "{(both (Some 1) (Some 2)) | ?}"
  ()
```
