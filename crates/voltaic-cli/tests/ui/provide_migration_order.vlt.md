# A migration altering what does not exist yet

VLT0182: a migration may only alter what an earlier one created, and the refusal names the
file of the directory and the line within it.

```voltaic
@voltaic::provide "schema/migrations"
module db
  pub one : i32
  one = 1

main : ()
main = println! \-> "{(db::one)}"
```
