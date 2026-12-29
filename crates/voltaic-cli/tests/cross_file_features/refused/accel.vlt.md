# accel

Not part of the workspace: `refused_a_dimension_its_units_file_does_not_declare` copies it
into `up`. It measures metres per second squared, which `measure.vlt.md` never declares, so
no file declares its type or its arithmetic, and the import is refused.

```voltaic
import crate::measure::{m, s}

pub accel : f64 m/s²
accel = 9.81 m/s²
```
