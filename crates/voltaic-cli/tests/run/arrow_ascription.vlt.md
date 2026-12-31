# arrow_ascription

The last column of [doc 141 §6.1](<../../../../docs/141 - Names, Records and Declarations.md#61-the-40-spelling>)'s
table, beside `run/arrow_positions.vlt.md`'s: a parenthesised arrow in a local binding's
ascription, a module-scope value's type or a type alias is the `fn` pointer, as it is in a
field. `fn (…)` says the same thing explicitly, and `dyn (…)` inside a `Box` is still
`dyn Fn`. Until #525 finished, the ascription was `VLT0136`.

```voltaic
type Step = (u8 -> u8)

bump : u8 -> u8
bump n = n + 1

STEPS : [(u8 -> u8); 2] = [bump, bump]

main =
  f : (u8 -> u8) = bump
  g : fn (u8 -> u8) = bump
  h : Box (dyn (u8 -> u8)) = Box.new bump
  s : Step = bump
  print "{f 1} {g 2} {h 3} {s 4} {(STEPS[1]) 5}"
```
