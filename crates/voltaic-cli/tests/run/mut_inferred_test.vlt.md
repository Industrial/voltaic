# mut_inferred_test

#518, run. A binding inside a `test` is inferred `mut` as one inside a function is, though
Lattice does not walk a test's body in its ordinary query: the driver walks each test as a
function of the same body for this question alone. The program's run is `main`; the test
module's Rust is in `tests/snapshots/generated_rust.txt`.

```voltaic
data Tally
  n usize

  bump : &mut Self -> ()
  bump =
    n += 1

Tally.new : Self
Tally.new = Tally n: 0

main =
  t = Tally.new!
  t.bump!
  print "{t.n}"

test "a tally counts"
  t = Tally.new!
  t.bump!
  xs = Vec.new!
  xs.push 1
  k = 0
  k += 1
  assert_eq t.n k
```
