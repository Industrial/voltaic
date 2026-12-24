# provided

Every definition here is unsigned, and its only typed anchor is a provided
method of a trait `probe` declares (#623). `Gauge.pair` and `Gauge.same` are
written once, in the trait, and the import gives them to `Countdown`, which
does not override them, with `Self` and `Self::Reading` substituted. `tagged`
has a variable of its own in its result, so its row is a member scheme (doc
112 §14), and `marked` is the pair of the literal it passes and `Countdown`'s
`u8`.

```voltaic
import probe::{Gauge, countdown}

both k = (countdown k).pair ()

again k = (countdown k).same ()

marked k = (countdown k).tagged 1
```
