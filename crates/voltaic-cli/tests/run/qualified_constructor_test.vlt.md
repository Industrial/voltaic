# qualified_constructor_test

Issue 594: a path with lowercase leading segments names a constructor after
`is`, as in `o is std::cmp::Ordering::Less`.

```voltaic
import std::cmp::Ordering

data Severity
  = Error
  | Warning

rank : &Severity -> i32
rank s =
  | s is crate::Severity::Error = 1
  | _                           = 2

order : Ordering -> i32
order o =
  | o is std::cmp::Ordering::Less = 1
  | o is Ordering::Greater        = 3
  | _                             = 2

main : ()
main =
  a = rank $ &Severity::Error
  b = rank $ &Severity::Warning
  x = 1
  y = 2
  c = order $ x.cmp (&y)
  println! \-> "{a} {b} {c}"
  ()
```
