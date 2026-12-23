# comprehension_pattern

#648. A generator may destructure what it draws: in a list, a set and a
map comprehension, beside a guard, nested, and under `par`. The drawn
names shadow an outer one instead of the generator being dropped.

```voltaic
main : ()
main =
  pairs  = [(1, "one"), (2, "two"), (3, "three")] : Vec (u32, &str)
  k      = 100
  listed = [k + 1 | (k, _) in pairs.iter ()]
  print "{listed | ?} {k}"
  lengths = {word.len () | (_, word) in pairs.iter ()}
  print "{lengths | ?}"
  named = {*k: word.len () | (k, word) in pairs.iter ()}
  print "{named | ?}"
  odd = [*word | (n, word) in pairs.iter (), n % 2 == 1]
  print "{odd | ?}"
  crossed = [a * b | (a, _) in [(1, 0), (2, 0)], (b, _) in [(10, 0), (20, 0)], a < b]
  print "{crossed | ?}"
  nested = [a + b + c | ((a, b), c) in [((1, 2), 3), ((4, 5), 6)]]
  print "{nested | ?}"
  doubled = par [n * 2 | (n, _) in pairs.clone ()]
  print "{doubled | ?}"
  ()
```
