# shape

A Voltaic class. Its requirements are published in this file's sidecar, which is how an
instance in another file or crate is signed.

```voltaic
pub class Shape
  area : &Self -> f64
  describe : &Self -> &'static str
```
