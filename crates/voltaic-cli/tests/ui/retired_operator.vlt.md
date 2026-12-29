# The removed operator declaration

#536's census removed `infixl`, `infixr` and `infix` (`docs/DECLINED.md`). The declaration
still parses, so `voltaic migrate` can read it and write each use as the call it lowered
to, but anywhere else it is `VLT0118`, whose help names the call. A use of the operator
reports nothing of its own: the declaration is the one place to fix.

```voltaic
merge : u32 -> u32 -> u32
merge a b = a + b

infixl 6 <+> = merge

total : u32
total = 1 <+> 2 <+> 3
```
