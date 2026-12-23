# A statement outside the DDL subset

VLT0182: a statement outside the DDL subset is refused at its line.

```voltaic
@voltaic::provide "schema/statement.sql"
module db
  pub one : i32
  one = 1

main : ()
main = println! \-> "{(db::one)}"
```
