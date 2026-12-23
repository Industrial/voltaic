# An unproved implied-subject refinement

VLT0803: the implied-subject spelling is checked like the one that names the parameter.
`len` is `xs.len`, and an empty list does not establish it.

```voltaic
head : &[i64] -> i64
head (xs where len > 0) = xs[0]

main : ()
main =
  empty : Vec i64 = Vec::new ()
  println! \-> "{(head (&empty))}"
  ()
```
