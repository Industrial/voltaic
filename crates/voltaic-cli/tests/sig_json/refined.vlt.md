# refined

A refined type's predicate in `--json`: the linear form, and the JSON Schema
keywords for its single-variable bounds, with anything else unmapped (#52).

```voltaic
@voltaic::refine check = Percent::parse
data Percent u8 where it.0 >= 0 && it.0 <= 100 && (it.0 == 0 || it.0 >= 5)

pub Percent::parse : u8 -> Option Percent
Percent::parse n =
  | n <= 100 && (n == 0 || n >= 5) = Some $ Percent n
  | _                              = None
```
