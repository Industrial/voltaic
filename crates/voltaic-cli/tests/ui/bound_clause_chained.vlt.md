# Two bound clauses

A signature has one bound clause. A second `=>` used to lower to a parameter typed
`Describe<B> => &A`; it is refused, naming the one clause.

```voltaic
class Describe
  describe : &Self -> String

describe (n i32) = "the number {n}"

both : Describe a => Describe b => &a -> &b -> String
both x y = "{x.describe ()} and {y.describe ()}"

main : ()
main =
  print "{both (&1) (&2)}"
  ()
```
