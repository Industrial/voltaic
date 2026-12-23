# Literals

A program for `records.rs`, which solves it with Lattice and checks the case its name gives: literals. The test concerns how a record literal gets the type of its `data` declaration.

```voltaic
data Named
  label String

data Pair
  first  a
  second a
  count  u32

data Shape
  = Circle
    radius f64
  | Rect
    w f64
    h f64

data Outer
  inner Named
  size  u32

punned label = Named {
  label,
}

written text = Named {
  label = text,
}

paired flag = Pair {
  first = flag,
  second = true,
  count = 2,
}

apart flag text = (Pair {
  first = flag,
  second = true,
  count = 1,
}, Pair {
  first = text,
  second = "x",
  count = 2,
})

circle r = Circle {
  radius = r,
}

qualified w = Shape::Rect {
  w,
  h = 1.0,
}

nested label = Outer {
  inner = Named {
    label,
  },
  size = 3,
}

respread base = Outer {
  size = 1,
  ...base
}

rebuilt label =
  first = Outer {
    inner = Named {
      label,
    },
    size = 1,
  }
  first {
    size = 2,
  }

updated base = base {
  size = 4,
}

foreign x = Elsewhere {
  value = x,
}

instance Named
  fresh : String -> Self
  fresh label = Named {
    label,
  }
```
