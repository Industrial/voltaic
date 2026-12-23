# Rename in a class with a copy name

Two functions, `t` and `u`, constrained by `Shape a` and each calling `area`. `rename_refusals.rs` renames `u` to `t_p`, which a specialised copy of `t` could also spell, and records the refusal `VLT0714` in `copy_names.stderr` ([doc 103 §3.3](<../../../../../docs/103 - 105 - Specialised Classes.md>)).

```voltaic
class Shape a
  area : a -> f64

t : Shape a => a -> f64
t x = area x

u : Shape a => a -> f64
u x = area x * 2.0
```
