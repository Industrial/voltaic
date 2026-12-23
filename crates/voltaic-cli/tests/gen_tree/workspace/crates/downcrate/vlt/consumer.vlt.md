# consumer

The downstream crate reads `Point` from `upcrate`: `read` takes the plain field `x`, and `reach` calls the public member `depth`.

```voltaic
import upcrate::Point

reach : &Point -> f64
reach p = p.depth

read : &Point -> f64
read p = p.x
```
