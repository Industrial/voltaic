# A broadcast section

A broadcast has no section, because its lowering is chosen from the types of both operands
and a section leaves one of them out.

```voltaic
doubled : Vec (Vec i64) -> Vec i64
doubled rows = (rows.iter ()).map (.* 2)
```
