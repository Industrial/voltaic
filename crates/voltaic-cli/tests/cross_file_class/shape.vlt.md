# shape

The `Shape` class: two requirements, `area` and `describe`. The sidecar published beside this file carries them, which is how the instances in the sibling files are signed from the class without it being in their file.

```voltaic
pub class Shape
  area : &Self -> f64
  describe : &Self -> &'static str
```
