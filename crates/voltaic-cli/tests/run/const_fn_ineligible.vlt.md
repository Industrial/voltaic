# const_fn_ineligible

#521 (doc 140 §10.1): a function whose body leaves the const-safe list stays a plain
`fn`, silently. `digits` calls a method, `noisy` prints, and `countdown` calls itself;
none is `const`, and nothing is reported.

```voltaic
digits : u32 -> usize
digits n = n.to_string ().len ()

noisy : u32 -> u32
noisy n =
  print "computing"
  n + 1

countdown : u32 -> u32
countdown n =
  | n == 0 = 0
  | _      = countdown $ n - 1

main =
  print "{(digits 1234)} {(noisy 1)} {(countdown 3)}"
```
