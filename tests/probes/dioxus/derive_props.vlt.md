# Derived props

Props structs derive Props, Clone and PartialEq.

```voltaic
-- leaf: v5
@derive Props Clone PartialEq
pub data HelloProps
  pub name  String
  pub count u32
```
