# A bare `async move` block

A bare `async move` block owning its capture.

```voltaic
-- leaf: v3
-- gap: G3
pub spawnable : String -> impl std::future::Future<Output = usize> + Send + 'static
spawnable s = async move
  s.len ()
```
