# A value-only update the `record` rewrite cannot write

`p { x = 99 }` names no type, and both 4.0 spellings need one or two statements
([doc 141 §2.5](<../../../../../docs/141 - Names, Records and Declarations.md#25-the-migrator-rewrite>)),
so the rewrite refuses the file and names the two spellings in its reason.

```voltaic
@derive Debug Clone Copy
data Point
  x i32
  y i32

main : ()
main =
  p = Point {
    x = 1,
    y = 2,
  }
  r = p {
    x = 99,
  }
  print "{r:?}"
  ()
```
