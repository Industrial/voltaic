# A module-scope value rustc cannot compute

VLT0150 (#521, doc 140 §10.5): `GREETING`'s value calls `greeting`, which prints, so it
cannot be computed at compile time. The help names `@lazy` rather than making it lazy
silently.

```voltaic
greeting : u32 -> u32
greeting n =
  print "computing"
  n

GREETING : u32 = greeting 3

main =
  print "{GREETING}"
```
