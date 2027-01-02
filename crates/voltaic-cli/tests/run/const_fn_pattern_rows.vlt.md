# const_fn_pattern_rows

#521, by the owner's ruling of 2027-01-01: pattern rows over primitives are on the
const-safe list, so a function whose body tests its argument against literals, ranges and
`_` is emitted `const fn` like one built from guards. `parity` rows on an expression, `band`
on a parameter with a range and a guard, and `pick` binds a tuple. `TABLE` proves all three:
a `const` may only call a `const fn`, so rustc builds this file only if each was inferred.

```voltaic
parity : u32 -> u8
parity n =
  | n % 2 is 0 = 0
  | _          = 1

band : u32 -> u8
band n =
  | n is 0             = 0
  | n is 1..=9         = 1
  | n is m and m < 100 = 2
  | _                  = 3

pick : u32 -> u32 -> u32
pick a b =
  | (a, b) is (0, y) = y
  | (a, b) is (x, _) = x

TABLE : [u8; 6] = [parity 7, parity 8, band 0, band 5, band 42, band $ pick 0 500]

main =
  print "{TABLE | ?}"
```
