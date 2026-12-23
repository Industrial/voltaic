# app

Implicit propagation into another crate of the workspace that has no sidecar. `kin::port` is called by its path and `first` by an imported name, and each gets its `?` from the return type `kin`'s source writes: `listen` and `initial` propagate. `kin::length` cannot fail and gets none, as `measured` shows. The file opts in with `@!voltaic::propagate`; see [doc 95 §1.3](<../../../../docs/94 - 96 - Mode Inference.md>).

```voltaic
@!voltaic::propagate

import kin::first

listen : &str -> Result u16 String
listen text =
  port = kin::port text
  Ok $ port + 1

initial : &str -> Option char
initial text =
  c = first text
  Some c

measured : &str -> Result usize String
measured text = Ok $ kin::length text
```
