# measured

`measured` takes a `Box`, whose `width` member satisfies the `Sized` class. `voltaic explain` shows the call to `.side` and what it resolves to.

```voltaic
class Sized
  width : &Self -> f64

data Box
  side f64

  width : f64
  width = side

measured : &Box -> f64
measured b = b.side
```
