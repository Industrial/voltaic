# A body that names a type parameter

`convert`'s body calls `U::from`, and renaming `U` to the variable `u` in the signature
would not reach it ([doc 141 §4.5](<../../../../../docs/141 - Names, Records and Declarations.md#45-the-migrator-rewrite>)),
so the rewrite refuses the file as manual.

```voltaic
convert : given <U: From<T>, T> T -> U
convert t = U::from t

main : ()
main =
  wide : u64 = convert 5u32
  println! \-> "{wide}"
  ()
```
