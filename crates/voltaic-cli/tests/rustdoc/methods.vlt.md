# methods

Every definition here is unsigned, and its only typed anchor is a method of
a `probe` type (#45, leaf 45d): an inherent method read as a field and called
with an argument, and a trait method. With
probe-0.1.0-61.vlt.sig in the cache each one takes the method's return type.

```voltaic
import probe::{Area, Circle, Point}

length x = (Point::new x 1.0).norm

grown x = (Point::new x 1.0).scaled 2.0

ring k = (Circle::unit ()).area () * k
```
