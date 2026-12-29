# The removed broadcast operators

#536's census removed `.+`, `.-`, `.*` and `./` (`docs/DECLINED.md`). Each still parses, but
is `VLT0118` at every use, and `voltaic migrate` has no rewrite for it: the Rust it lowered
to was chosen from its operands' types, so the help names the iteration to write instead.

```voltaic
scaled : &[f64] -> f64 -> Vec f64
scaled xs k = (xs .* k).collect ()
```
