# Record fields

A program for `modes.rs`, which solves it with Lattice and checks the case its name gives: record fields. The test concerns the access modes Lattice infers for parameters.

```voltaic
data Named
  label String

data Counter
  value u32

  Self
    bump self =
      self.value += 1
      self.value

    in_record self = Pair {
      left = self.bump!,
      right = self.value,
    }

    in_tuple self = (self.bump!, self.value)

    only_read self = Pair {
      left = self.value,
      right = 1,
    }

data Pair
  left  u32
  right u32

punned label = Named {
  label,
}

written label = Named {
  label = label,
}
```
