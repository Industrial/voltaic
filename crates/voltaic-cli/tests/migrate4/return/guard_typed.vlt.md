# A guard binding with a type

The rewrite has no place for the type in a `| e is P =` row, so it leaves the site.

```voltaic
widened : Option u32 -> u64
widened item =
  Some value : Option u32 = item else return 0
  value.into ()
```
