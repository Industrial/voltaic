# A provided name that clashes

VLT0184: the schema's `users` becomes `Users`, which the module already declares.

```voltaic
@voltaic::provide "schema/users.sql"
module db
  pub data Users = Users

main : ()
main = println! \-> "clash"
```
