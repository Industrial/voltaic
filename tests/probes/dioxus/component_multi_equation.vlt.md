# A component of several equations

Several equations must keep the prop name rather than a generated one.

```voltaic
-- leaf: v5
-- gap: G4
@component
Badge : u32 -> Element
Badge 0     = render_empty ()
Badge count = render_count count
```
