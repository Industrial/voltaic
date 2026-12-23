# A macro call as a macro argument

A macro argument that is itself a macro call.

```voltaic
-- leaf: v9
-- gap: G26
pub check : ()
check = assert_eq! \-> (env! \-> "CARGO_PKG_NAME") \-> "x"
```
