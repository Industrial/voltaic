# An unmarked call of an async copy

A call whose row is `async` once `retry`'s effect variable is instantiated reaches the
async copy `retry_async`, and Voltaic inserts no await. Mark it with `<-`, or call
`retry_async` by name.

```voltaic
retry : u32 -> (u32 -> Result u64 String) -> Result u64 String
retry attempts op =
  mut tried = 0
  loop
    got <- op tried
    | got.is_ok () || tried + 1 >= attempts =
      break got
    tried += 1

fetch : async u32 -> Result u64 String
fetch n = Ok $ u64::from n

fetched : async Result u64 String
fetched = retry 3 fetch
```
