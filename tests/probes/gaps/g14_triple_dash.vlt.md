# The `-- |` doc comment

The documented doc-comment spelling, `-- |`, becomes `///`. The doc comment stays in the
code, because it is what the probe checks.

```voltaic
-- leaf: v9
-- gap: G14
-- | The tier for a spend.
pub tier : u64 -> &'static str
tier spend
  | spend > 1_000 = "gold"
  | _             = "basic"
```
