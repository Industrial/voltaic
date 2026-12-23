# A component body in an item-level hatch

The 0.2.0 workaround: the whole component body in an item-level hatch.

```voltaic
-- leaf: v0
rust """
  pub fn Card() -> Element {{
      rsx! {{ div {{ "hello" }} }}
  }}
"""
```
