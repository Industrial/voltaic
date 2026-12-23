# A provider attribute not on a module

VLT0180: the provider fills an inline module, so its attribute goes above one.

```voltaic
@voltaic::provide "schema/users.sql"
count : i32
count = 0

main : ()
main = println! \-> "{count}"
```
