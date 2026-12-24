# bang_apply

#509, `VLT0172`. A `!` call takes no arguments, so an argument juxtaposed after one at the
head of an application could only apply the call's result, which is rare enough to be
written `(c.make!) 3`: [doc 139 §6.5](<../../../../docs/139 - Voltaic 4 Tokens.md#65-diagnostics>).

```voltaic
data Maker
  base u64

  make : &Self -> u64
  make = base

main : ()
main =
  c = Maker { base = 1 }
  n = c.make! 3
  print "{n}"
  ()
```
