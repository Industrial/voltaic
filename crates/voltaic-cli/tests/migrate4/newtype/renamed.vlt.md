# A `newtype` whose constructor is not named for its type

`data Reading = Celsius f64` would be an enum, not the struct the `newtype` declared
([doc 141 §3.5](<../../../../../docs/141 - Names, Records and Declarations.md#35-the-migrator-rewrite>)),
so the rewrite refuses the file as manual.

```voltaic
newtype Reading = Celsius f64

main : ()
main =
  println! \-> "{(Celsius 20.0).0}"
  ()
```
