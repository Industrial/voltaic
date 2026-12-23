# teller

`rest` calls `withdraw` from another file, and passes the result to `spend`, whose second parameter requires `n <= b`. The caller can only discharge that from `withdraw`'s published postcondition.

```voltaic
import crate::bank::withdraw

spend : u64 -> u64 -> u64
spend b (n where n <= b) = b - n

pub rest : u64 -> u64 -> u64
rest total cost =
  left = withdraw total cost
  spend total left
```
