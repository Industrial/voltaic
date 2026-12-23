# lib

The `beta` crate imports `alpha::double` and builds `quadruple` on it. `label` returns a `String` from an `i32` and so fails to type, which is the error the check reports against this file. `hatched` is a `rust` block, written straight into the output, whose body does not type either; the report names the `.vlt.md` for the first and the generated `.rs` for the second.

```voltaic
import alpha::double

pub quadruple : i32 -> i32
quadruple n = double $ double n

pub label : i32 -> String
label n = double n

rust """
  pub fn hatched() -> u32 {{
      "not a number"
  }}
"""
```
