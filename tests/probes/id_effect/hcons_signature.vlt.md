# An `HCons` environment in a signature

An `HCons` environment in a signature.

```voltaic
-- leaf: v0
provide : Effect u32 E (HCons (Tagged DbKey Db) HNil) -> Db -> Effect u32 E HNil
provide program db = program.provide db
```
