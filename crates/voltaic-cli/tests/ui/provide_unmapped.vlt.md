# An unmapped column type

VLT0183: `uuid` has no type in `std`, so it must be mapped on the attribute.

```voltaic
@voltaic::provide "schema/unmapped.sql" timestamptz = std::time::SystemTime
module db
  pub one : i32
  one = 1

main : ()
main = println! \-> "{(db::one)}"
```
