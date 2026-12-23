# sib

`shape` adds two borrowed integers and `risky` returns a `Result`. `top.vlt.md` calls both through the sibling without a sidecar to read them.

```voltaic
pub shape : &i32 -> &i32 -> i32
shape a b = *a + *b

pub risky : i32 -> Result i32 String
risky n = Ok n
```
