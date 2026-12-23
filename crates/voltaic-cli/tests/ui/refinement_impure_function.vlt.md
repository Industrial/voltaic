# An impure function in a predicate

VLT0801: a function named in a predicate must have an empty effect row. `limit` prints, so
two calls to it need not agree, and treating it as an uninterpreted symbol would prove
things that are false.

```voltaic
limit : usize -> usize
limit n =
  println! \-> "asked"
  n

take : usize -> usize
take (n where n <= limit 3) = n

main : ()
main = ()
```
