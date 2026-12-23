# A via-derive of a trait returning `Self`

`Default::default` returns `Self`, so a delegating impl would hand back the wrapper rather
than the declared type.

```voltaic
import std::cmp::Reverse

@derive Default via Reverse
data Score u32

main : ()
main =
  println! \-> "{(Score 1).0}"
  ()
```
