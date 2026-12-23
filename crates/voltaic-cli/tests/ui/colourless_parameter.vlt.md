# An unmarked call of a colourless callback

Inside a colourless function every call of the effect-polymorphic callback is marked with
`<-`. The second call here is not, so the async copy would call an `AsyncFn` without
awaiting it.

```voltaic
retry : u32 -> (u32 -> Result u64 String) -> Result u64 String
retry attempts op =
  got <- op 0
  | got.is_ok () || attempts < 2 = got
  | _                            = op 1
```
