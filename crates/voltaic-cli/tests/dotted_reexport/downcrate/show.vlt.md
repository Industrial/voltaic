# The dependant

It names `Thing` and `Other` without importing either, so both `use` lines must be implied from the upstream `lib`.

```voltaic
pub size : &Thing -> u32
size t = t.n

pub other : &Other -> u32
other o = o.m
```
