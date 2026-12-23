# top_one

A caller of `one`'s two-parameter `copied`: `copied (&a) $ &b` must fold to
`copied(&a, &b)` by the arity of the module it imports from (Industrial/voltaic#671).

```voltaic
import crate::one::copied

go : i32 -> i32
go n =
  a = n
  b = n
  c = n
  copied (&a) $ &b

main : ()
main = ()
```
