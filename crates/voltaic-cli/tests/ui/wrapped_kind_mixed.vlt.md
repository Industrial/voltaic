# A type constructor parameter used inconsistently

A data type's parameter is a type constructor when its fields apply it, and then every
field must apply it to one argument. `Mixed` holds `f` bare in one field and `Twice`
applies `f` to two arguments in another, so neither has a kind, and each is `VLT0129`.
`User u8` gives a type where a type constructor belongs, which is `VLT0129` too.

```voltaic
data Mixed
  first  (f u8)
  second f

data Twice
  first  (f u8)
  second (f u8 u8)

data User
  name (f String)

named : User u8 -> u8
named _ = 0

main : ()
main =
  println! \-> "unreachable"
  ()
```
