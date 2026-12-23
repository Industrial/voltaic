# The retired `try`

`try` deleted: a block in which `?` returns from the block is a function that returns the
`Option` or `Result`. `voltaic migrate` respells the function-tail form; a `try` bound to
a name becomes a helper function, which is what this fixture is refused for.

```voltaic
first : &Option usize -> Option usize
first o =
  inner = .clone o
  r = try
    n = inner?
    Some n
  r

main : ()
main =
  println! \-> "{(first (&None))}"
  ()
```
