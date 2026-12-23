# The retired `?.`

`VLT0117`: `?.`, optional chaining, is retired. `x? .f`, with a space, is the spelling.

```voltaic
data Holder = Holder { tag : String }

first : &Option Holder -> Option usize
first u =
  inner = .as_ref u
  spaced = .len (&inner? .tag)
  glued = &u?.tag
  Some spaced

main : ()
main =
  println! \-> "{(first (&None))}"
  ()
```
