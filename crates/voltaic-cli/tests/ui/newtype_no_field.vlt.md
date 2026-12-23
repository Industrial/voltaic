# A `newtype` with no field

A `newtype` that wraps nothing is `VLT0111`. rustc accepts `#[repr(transparent)]` on a
unit struct, so it is no backstop here. `data Zero = Zero` is the unit struct that was
meant.

```voltaic
newtype Zero = Zero
```
