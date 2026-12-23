# Inferred signatures of functions

Public and crate-visible functions written without a signature beside signed ones, and `loose`, whose signature cannot be inferred. `session.rs` checks the hint on each and the refusal on `loose`.

```voltaic
data Point
  x    f64
  name String

label : &Point -> &String
label p = &p.name

pub shown p = label p

pub(crate) doubled n = scaled n

scaled : u64 -> u64
scaled n = n * 2

loose p = p.x
```
