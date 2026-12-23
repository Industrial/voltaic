# user_len

#627: a field named `len` on a user type is an `i32` here, not a collection's
length, so it is not known to be non-negative.

```voltaic
data Bag
  len i32

need : i32 -> i32
need (n where n >= 0) = n

take : &Bag -> i32
take b = need b.len

main : ()
main =
  println! \-> "{(take (&Bag { len = 3 }))}"
  ()
```
