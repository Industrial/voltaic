# A colourless function that recurses with its callback

A colourless function that reaches itself with its own callback would make its async copy
a recursive `async fn`, which Rust sizes only behind `Box::pin`. Voltaic inserts no
allocation, so it is refused.

```voltaic
retry : u32 -> (u32 -> Result u64 String) -> Result u64 String
retry attempts op =
  got <- op attempts
  | got.is_ok () || attempts == 0 = got
  | _                             =
    again <- retry (attempts - 1) op
    again
```
