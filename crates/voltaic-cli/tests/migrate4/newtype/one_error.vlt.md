# An `errors` block of one row

`data Oops = Bad u32 "bad {0}"` publishes its variant's field, `Oops.0 field`, which the
`errors` block did not, so the sidecar gains a row while the Rust stays the same. The
sidecar gate forgives exactly that row for the type the rewrite merged.

```voltaic
errors Oops
  Bad u32  "bad {0}"

pub check : u32 -> Result u32 Oops
check n =
  | n > 3 = Err $ Bad n
  | _     = Ok n
```
