# An empty range

VLT0156: a range whose lower bound is above its upper bound holds no value, so no `new`
could ever return one.

```voltaic
data Backwards = 10..=1
```
