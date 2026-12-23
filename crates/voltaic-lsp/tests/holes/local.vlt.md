# local

A local of exactly the hole's type ranks first, above the parameter of the
same type, and above a function that would leave a hole of its own.

```voltaic
data Order
  total u64
  lines usize

price : Order -> u64
price o = o.total

summary : Order -> u64 -> u64
summary order fee =
  base : u64 = 3
  fee + ?amount
```
