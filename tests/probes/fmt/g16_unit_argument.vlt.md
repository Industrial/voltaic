# A unit argument through the formatter

`voltaic fmt` must not rewrite `f (())` into the zero-argument call `f ()`.

```voltaic
-- leaf: v9
-- gap: G16
pub unit : () -> u32
unit u = 1

pub call : u32
call = unit (())
```
