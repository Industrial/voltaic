# colourless

#152: an await of a call whose row holds an effect variable adds no `async`.

```voltaic
retry : u32 -> (u32 -> Result u64 String) -> Result u64 String
retry attempts op =
  got <- op attempts
  got

doubled : (u32 -> Result u64 String) -> Result u64 String
doubled op =
  got <- ~retry 3 op
  got

@async
fetch : u32 -> Result u64 String
fetch n = Ok $ u64.from n

flaky : u32 -> Result u64 String
flaky n = Ok $ u64.from n

@async
fetched : Result u64 String
fetched =
  got <- ~retry 3 fetch
  got

direct : Result u64 String
direct = retry 3 flaky

concrete : (u32 -> Result u64 String) -> Result u64 String
concrete op =
  got <- fetch 1
  op 2
```
