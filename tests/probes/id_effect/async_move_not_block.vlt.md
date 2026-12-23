# `async move` without a block

`async move` must be followed by an indented block.

```voltaic
-- leaf: v3
pub bad : String -> impl std::future::Future<Output = usize>
bad s = async move s.len ()
```
