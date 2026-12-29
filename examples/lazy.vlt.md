# A lazy local

`@lazy` above a local binding defers its value to the first use and keeps it for every use
after that. The binding becomes `std::cell::LazyCell::new(move || e)`, and every use of the
name reads through it as `*name`, so Lattice and the reader both see the value's own type.
`computing 7 squared` is printed once, after the line that says nothing has been computed
and before the first use, and the uses after it read the value that one evaluation
produced. [Doc 116](<../docs/116 - 118 - Opt-in Laziness.md>) is the design.

```voltaic
expensive : u64 -> u64
expensive n =
  print "computing {n} squared"
  n * n

main =
  @lazy
  answer = expensive 7
  print "nothing computed yet"
  print "first use: {answer}"
  print "second use: {answer + 1}"
  doubled = answer * 2
  print "third use: {doubled}"
  @lazy
  shout = "lazy".to_uppercase!
  print "{(shout.len!)} letters in {(&shout)}"
```
