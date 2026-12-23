# A comparison chain that changes direction

A comparison chain runs in one direction. `<` then `>` says nothing a reader can check at
a glance, so it is refused with the `&&` spelling.

```voltaic
outside : u32 -> bool
outside i = 0 < i > 10
```
