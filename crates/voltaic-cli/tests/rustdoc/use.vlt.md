# use

Every definition here is unsigned, and its only typed anchor is a call into
the `probe` dependency (#45). With probe-0.1.0-61.vlt.sig in the cache each
one is inferred from the imported signature; without it each stays a hole.

```voltaic
import probe::Point

read s = probe::parse s

made x = Point::new x 2.0

across p = (Point::new p 0.0).x

round n = probe::Shape::sides n

both a b = probe::pair (probe::parse a) (b and true)
```
