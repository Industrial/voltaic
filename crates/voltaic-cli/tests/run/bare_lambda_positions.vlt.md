# Lambdas without the backslash, in every position

#507: a lambda is written `x -> body` at the start of an expression slot, after `(`, `[`,
`,`, `=`, `$`, `->` or `else`, and a typed parameter is bracketed. Each binding
below is one accepted row of
[doc 139 §4.1](<../../../../docs/139 - Voltaic 4 Tokens.md#41-the-40-spelling-the-admission-rule-and-the-ambiguity-table>)'s
ambiguity table, numbered as there; the refused rows 9, 16 and 17 are `ui/lambda_*` cases.
Row 18, the arrow in a signature, is `twice`'s own signature. Row 8, an ascription to an arrow
type, is pinned by `voltaic-parser`'s `both_spellings` test instead, because Lattice reads `fn(u32) -> u32`
and `u32 -> u32` as two types (`VLT1004`), which has nothing to do with the lambda. Row 19, a
lambda after an argument label, is a bracketed argument like row 1. Rows 10 and 11 were the
lambdas after `move`, which batch 10 retires (#510): row 10's inner lambda escapes, so its
capture is marked `a@owned` and the `move` is emitted, and row 11's does not, so it is an
ordinary lambda.

```voltaic
twice : u32 -> u32
twice x = x * 2

parsed : &str -> u32
parsed text = text.parse! else _ -> 0

main =
  xs = [1u32, 2, 3]
  row1 : Vec u32 = (xs.iter!.map (x -> x * 2)).collect!
  row2 = xs.iter!.fold 0 (acc x -> acc + x)
  pairs = [(1u32, 2u32), (3, 4)]
  row3 : Vec u32 = (pairs.iter!.map ((l, r) -> l + r)).collect!
  row4 = (_ -> 0u32)
  row5 = (() -> 1u32)
  row6 = (-> 42u32)
  row7 = "abc".chars!.all ((c : char) -> c.is_ascii!)
  row10 = a -> b -> a@owned + b
  n = 5u32
  row11 = x -> x + n
  row12 = parsed "x"
  row13 = (x -> x + 1) 3
  row14 : Vec u32 = (xs.iter!.map (x ->
    doubled = x * 2
    doubled + 1)).collect!
  row15 : [(u32 -> u32); 2] = [x -> x + 1, y -> y * 3]
  print "{row1 | ?} {row2} {row3 | ?} {(row4 7)} {(row5 (()))} {(row6!)} {row7}"
  print "{((row10 1u32) 2)} {(row11 1)} {row12} {row13} {row14 | ?} {(row15[0] 1)} {(row15[1] 2)} {(twice 4)}"
```
