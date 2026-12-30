# mut_inferred_associated

#788, run. A binding built by a call through the type, `Counter.start 3`, holds the type the
member's signature names, `Self` read as `Counter`, so a later call of a member that takes
`&mut self` makes it `let mut`.

```voltaic
class Tally
  bump : &mut Self -> ()
  start : u32 -> Self
  current : &Self -> u32

data Counter
  value u32

Counter.start : u32 -> Self
Counter.start n = Counter value: n

current (c Counter) = c.value

bump (c Counter) =
  c.value += 1
  ()

main =
  c = Counter.start 3
  c.bump!
  print "{c.current!}"
```
