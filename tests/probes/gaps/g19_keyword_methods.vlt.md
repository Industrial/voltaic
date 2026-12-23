# Methods named after keywords

Methods named after Voltaic keywords: `catch`, `with`, `union`.

```voltaic
-- leaf: v9
-- gap: G19
rust """
  pub struct S;
  impl S {{
      pub fn catch(&self) -> u32 {{ 1 }}
      pub fn with(&self) -> u32 {{ 2 }}
      pub fn union(&self) -> u32 {{ 3 }}
  }}
"""

pub total : S -> u32
total s = s.catch () + s.with () + s.union ()
```
