# A broadcast over a broadcast

A broadcast yields an iterator, so a broadcast over another one would need a length it
cannot check. Refused, with help to collect first.

```voltaic
fused : &[f64] -> &[f64] -> &[f64] -> Vec f64
fused a b c = (a .* b .+ c).collect ()
```
