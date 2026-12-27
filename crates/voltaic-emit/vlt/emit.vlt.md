# Emitting a program

`emit` is the plain entry point: the Rust for a program, without a source map or a source
text to read spellings from.

```voltaic
@!voltaic::propagate

import crate.expr.emit_with_map

pub emit : &Program -> String
emit program = (emit_with_map program "" "").0
```
