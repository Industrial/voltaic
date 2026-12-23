# wired

Every command that judges a file reads the imported signatures (#45, leaf
45e): `sig --emit`, `--verify`, `--require-signatures`, `--deny`, `--why` and
`fmt --check`. Both definitions are published. `read` is unsigned, so its
only typed anchor is the call into `probe`; `made` is written.

```voltaic
import probe::Point

pub read s = probe::parse s

pub made : f64 -> Point
made x = Point::new x 2.0
```
