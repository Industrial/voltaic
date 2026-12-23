# comprehension_three_generators

#659. Three or more generators may draw from one borrowed local. Nested
closures cannot say it: the middle one must be `move` to carry the name
drawn outside it, and that takes the local too (*captured variable cannot
escape `FnMut` closure body*). From three generators on the comprehension
is nested `for` loops pushing into a `Vec`, which is then collected into
whatever the context asks for.

```voltaic
triples : &[u32] -> Vec u32
triples xs = [a + b + c | a in xs.iter (), b in xs.iter (), c in xs.iter ()]

main : ()
main =
  xs     = [1, 2, 3] : Vec u32
  rising = [(a, b, c) | a in xs.iter (), b in xs.iter (), c in xs.iter (), a < b, b < c]
  print "{rising | ?}"
  print "{(triples (&xs)).len ()}"
  names = ["a".to_string (), "b".to_string ()] : Vec String
  words : Vec String = [(format! \-> "{x}{y}{z}") | x in names.iter (), y in names.iter (), z in names.iter ()]
  print "{words | ?}"
  seen = {a * b * c | a in xs.iter (), b in xs.iter (), c in xs.iter ()}
  print "{seen | ?}"
  grid = [i * 100 + j * 10 + k | i in 1..3, j in 1..3, k in 1..3, (i + j + k) % 2 == 0]
  print "{grid | ?}"
  print "{xs.len ()} {names.len ()}"
  ()
```
