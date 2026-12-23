# A provided schema by absolute path

VLT0181: a schema is named relative to the `.vlt`, never by an absolute path.

```voltaic
@voltaic::provide "/etc/hostname"
module db
  pub one : i32
  one = 1

main : ()
main = println! \-> "{(db::one)}"
```
