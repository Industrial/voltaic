# blanket_instance

#782, run. A top-level class block whose type is a bare variable its `=>` clause binds is a
blanket instance: `Display t => Describe t` is `impl<T: Display> Describe for T`, for every
type that has `Display`.

```voltaic
import std.fmt.Display

class Describe
  describe : &Self -> String

Display t => Describe t
  describe : &Self -> String
  describe it = format "<{it}>"

main =
  n    = 3
  word = "three"
  print "{n.describe!} {word.describe!}"
```
