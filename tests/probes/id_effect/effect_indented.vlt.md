# An indented `effect!` body

The indented form of an `effect!` body.

```voltaic
-- leaf: v2
-- gap: G2
load : u64 -> Effect User DbError R
load id = effect!
  let db = ~Db;
  let user = ~db.find(id);
  user
```
