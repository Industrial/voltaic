# top_two

A caller of `two`'s three-parameter `copied`: the `$` fold must reach
`copied(&a, &b, &c)` by the arity of the module it imports from (Industrial/voltaic#671).

```voltaic
import crate::two::copied

go : i32 -> i32
go n =
  a = n
  b = n
  c = n
  copied (&a) (&b) $ &c

main : ()
main = ()
```
