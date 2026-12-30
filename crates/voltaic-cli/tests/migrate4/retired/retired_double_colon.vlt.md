# The retired `::` path separator

Voltaic 4 writes a path with `.` (#512). `::` outside a `rust` block is `VLT0118`, and
`voltaic migrate` respells it.

```voltaic
import std::collections::HashMap

empty : HashMap String u32
empty = HashMap::new!
```
