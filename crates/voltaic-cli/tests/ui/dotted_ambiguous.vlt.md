# A dotted head that is a local and an imported module

`fmt` is a local here and also the module `import std.fmt.{self}` claims, so
`fmt.Error` cannot say which it means: value first would read the local's field.
`VLT0502` names both (#512, doc 141 §1.6).

```voltaic
import std.fmt.{self}

main =
  fmt = 2
  e = fmt.Error
  print "{fmt} {e | ?}"
```
