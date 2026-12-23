# A broadcast over an iterator

An iterator has no length to check, and `zip` would silently drop the longer side's tail,
so a broadcast over one is refused in favour of an explicit `zip`.

```voltaic
offsets : std::ops::Range i64 -> &[i64] -> Vec i64
offsets r xs = (r .+ xs).collect ()
```
