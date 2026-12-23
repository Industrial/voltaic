# Loops as rows of a do

A `loop` is a row like any other. Here three loops sit among the rows of one `do`: one that breaks with a value, a labelled pair, and a counting loop whose break carries nothing. The fixture checks that the first two are bound through `?` and that the third stays a plain statement. [doc 103 §4](<../../../../docs/103 - 105 - Specialised Classes.md>) has the form.

```voltaic
gate : Option u8 -> Option u8 -> Option u8
gate g ma = do
  -- a loop whose break carries a value is a row like any other
  loop
    break g
  'outer loop
    loop
      break 'outer g
  mut spins = 0
  loop
    spins += 1
    | spins > 2 =
      break
  a <- ma
  Some a
```
