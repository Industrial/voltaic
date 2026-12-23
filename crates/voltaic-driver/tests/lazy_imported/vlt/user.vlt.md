# Users of an imported lazy binding

`count` and `below` use `primes` from [`table`](table.vlt.md). `lazy_imported.rs` checks they use it as a lazy value, with no call.

```voltaic
import crate::table::primes

pub count : usize
count = primes.len ()

pub below : u32 -> usize
below limit = primes.partition_point (\p -> *p < limit)

pub first : u32
first = primes[0]

pub copy : Vec u32
copy = (&primes).to_vec ()
```
