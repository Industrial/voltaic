# The retired `#[…]` attribute

`#[…]` is no longer an attribute spelling; an attribute is written `@name`. `VLT0118`.

```voltaic
@derive Debug
data P = P { x : f64 }

#[derive(Clone)]
data Q = Q { y : f64 }
```
