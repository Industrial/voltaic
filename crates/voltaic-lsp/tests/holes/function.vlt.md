# function

No name in scope has the hole's type, so the function that returns it is
offered, applied to the parameter whose type is its argument's: depth two.

```voltaic
data Order
  total u64
  lines usize

price : Order -> u64
price o = o.total

doubled : Order -> bool -> u64
doubled order quick = 2 * ?cost
```
