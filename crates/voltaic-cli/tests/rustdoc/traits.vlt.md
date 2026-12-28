# traits

`counted` is unsigned, and its only typed anchor is `count`, a provided method of
`Iterator` that `probe::Countdown` has because it implements the trait (#681 item 2).
With probe_traits.imported in the cache, which a dependency's import writes with the
standard library's templates beside it, `counted` takes `count`'s `usize`; with
probe.imported, written without them, it stays a hole.

```voltaic
import probe::countdown

counted k = (countdown 3).count () + k
```
