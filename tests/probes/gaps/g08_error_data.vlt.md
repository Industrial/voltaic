# Variant docs on an error type

Variant docs on the error-data shape survive.

Errors.

```voltaic
-- leaf: v9
-- gap: G8
pub data ApiError
  -- | Not found.
  = NotFound u64 "no row {0}"
```
