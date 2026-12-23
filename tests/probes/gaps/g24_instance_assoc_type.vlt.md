# An associated type `type A = Self`

An instance defining an associated type, `type A = Self`.

```voltaic
-- leaf: v9
-- gap: G24
class HasSchema
  type Schema

  schema : &Self -> u32

data User
  id u32

  schema = id

type Schema User = Self
```
