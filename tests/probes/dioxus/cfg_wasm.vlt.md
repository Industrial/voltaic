# `cfg` on imports, items, statements and arms

`#[cfg(target_arch = "wasm32")]` on an import, an item, a statement and a case arm.

```voltaic
-- leaf: v5
@cfg target_arch "wasm32"
import std::rc::Rc

@cfg target_arch "wasm32"
pub on_web : u32
on_web = 1

pub platform : u32 -> u32
platform n =
  @cfg target_arch "wasm32"
  println! \-> "web"
  @cfg target_arch "wasm32"
  | n is 0 = 10
  | _ = n
```
