# A bound, for the bounds gate

`migrate4.rs` changes this bound, which the bounds gate must refuse.

```voltaic
pub shown : given <T: std::fmt::Display> T -> String
shown x = x.to_string ()
```
