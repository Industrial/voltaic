# Two functions, for the gate shapes

`migrate4.rs` runs test rewrites over this page and over the plain `.vlt` it writes from
it, each falsifying one gate shape.

```voltaic
pub twice : u64 -> u64
twice n = n + n

pub thrice : u64 -> u64
thrice n = n + n + n
```
