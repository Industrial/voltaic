# `use_resource` with a `move` closure

`use_resource(move || { let owned = s.clone(); async move { ... } })`, the Dioxus idiom,
checked under rustc against a stub with its `'static` bounds.

```voltaic
-- leaf: v3
-- gap: G3
rust """
  pub struct Resource<T>(core::marker::PhantomData<T>);
  pub fn use_resource<T, F, Fut>(_f: F) -> Resource<T>
  where
      F: FnMut() -> Fut + 'static,
      Fut: core::future::Future<Output = T> + 'static,
  {{
      Resource(core::marker::PhantomData)
  }}
"""

pub lengths : String -> Resource usize
lengths s = use_resource (move \->
  owned = s.clone ()
  async move
    owned.len ())
```
