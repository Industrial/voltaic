# The sync copy of a colourless function

The sync half of a colourless function: `retry` is written once over its callback's colour, and `retry_flaky`
reaches its sync copy. The `.rs` half is that copy written by hand, `impl Fn` and no
`.await`.

```voltaic
retry_flaky : u32 -> Result u64 String
retry_flaky attempts = retry attempts flaky

retry : u32 -> (u32 -> Result u64 String) -> Result u64 String
retry attempts op =
  mut tried = 0
  loop
    got <- op tried
    | got.is_ok () || tried + 1 >= attempts =
      break got
    tried += 1

flaky : u32 -> Result u64 String
flaky n =
  | n < 2 = Err $ "busy".to_string ()
  | _     = Ok $ u64::from n
```
