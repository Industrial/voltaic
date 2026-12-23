# pure

Three pure, total functions, `twice`, `square` and `both`, which no policy refuses.

```voltaic
twice : u64 -> u64
twice n = n + n

square : u64 -> u64
square n = n * n

both : u64 -> u64
both n = square $ twice n
```
