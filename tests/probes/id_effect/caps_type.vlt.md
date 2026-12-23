# `caps!` in type position

`caps!` in type position: types are verbatim text.

```voltaic
-- leaf: v9
-- gap: G15
run : Effect () AppError (caps![Db, Clock]) -> ()
run program = drive program
```
