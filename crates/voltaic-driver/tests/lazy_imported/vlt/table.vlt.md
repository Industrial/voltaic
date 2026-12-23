# A lazy table

`primes` is a `@lazy` binding, computed on first use. `lazy_imported.rs` checks its sidecar records the laziness for importers.

```voltaic
@lazy
pub primes : Vec u32
primes = (2..30).collect ()
```
