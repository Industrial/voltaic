# The retired pipe

`|>` is no longer an operator: `VLT0118`. A method takes its receiver first, `s.len ()`.

```voltaic
count : &str -> usize
count s = s |> .len
```
