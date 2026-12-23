# A name taken by an async copy

The async copy of `retry` is named `retry_async`, and both copies are public API, so a
declaration of that name is refused.

```voltaic
retry : u32 -> (u32 -> Result u64 String) -> Result u64 String
retry attempts op =
  got <- op attempts
  got

retry_async : u32 -> Result u64 String
retry_async n = Ok $ u64::from n
```
