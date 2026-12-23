# receiver_blanket

Plan 98 leaf 4: a receiver pattern that names a class constraint, `(s impl
Display)`, attaches the equation to every type satisfying it, as the
blanket `impl<S: Display> Describe for S` (owner decision Q9 on #31).

```voltaic
import std::fmt::Display

class Describe
  describe : &Self -> String

describe (s impl Display) = format! \-> "<{s}>"

main : ()
main =
  println! \-> "{(.describe 7)}"
  println! \-> "{(.describe "seven")}"
  ()
```
