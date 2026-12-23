# The retired `export`

Voltaic renamed `export` to `pub`. The old spelling is `VLT0118` and names the
replacement, in every visibility form. The parenthesised scope is skipped with the
keyword.

```voltaic
export limit : u32
limit = 8

export(crate) double : u32 -> u32
double n = n * 2
```
