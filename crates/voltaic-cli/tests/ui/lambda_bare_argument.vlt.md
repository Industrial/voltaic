# A lambda as a juxtaposed argument

#507: a lambda stands unbracketed only at the start of a slot, and an argument is not one,
so `xs.map x -> x * 2` is `VLT0171` with the bracketed spelling in its help (row 16 of
[doc 139 §4.1](<../../../../docs/139 - Voltaic 4 Tokens.md#41-the-40-spelling-the-admission-rule-and-the-ambiguity-table>)).

```voltaic
main : ()
main =
  xs           = [1u32, 2, 3]
  ys : Vec u32 = (xs.iter ().map x -> x * 2).collect ()
  print "{ys | ?}"
  ()
```
