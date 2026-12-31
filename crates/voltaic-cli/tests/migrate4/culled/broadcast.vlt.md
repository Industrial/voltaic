# A broadcast, which no rewrite writes

The broadcast operators are removed in Voltaic 4 and have no rewrite, because the Rust
each one lowered to was chosen from its operands' types
([`docs/DECLINED.md`](<../../../../../docs/DECLINED.md>)). The `over` rewrite's walk finds
them, and the run names each as a manual site, so a file holding one is never reported as
entirely mechanical.

```voltaic
revenue : &[f64] -> &[f64] -> f64
revenue prices quantities = (prices .* quantities).sum!

tripled : [i32; 3] -> [i32; 3]
tripled a = a .* 3

main =
  print "{(revenue (&[1.5, 2.0]) (&[2.0, 3.0]))}"
  a = [1, 2, 3]
  print "{(tripled a) | ?}"
```
