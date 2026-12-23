# arithmetic_conflict

#560: an arithmetic conflict names the two types that disagree, here the
sum's `u64` and the signature's `bool`, rather than `u64` twice.

```voltaic
wrong : u64 -> bool
wrong n = n + 1
```
