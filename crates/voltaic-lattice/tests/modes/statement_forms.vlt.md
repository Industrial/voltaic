# Statement forms

A program for `modes.rs`, which solves it with Lattice and checks the case its name gives: statement forms. The test concerns the access modes Lattice infers for parameters.

```voltaic
data Counter
  value u32

  Self
    bump self =
      self.value += 1
      self.value

    in_binding self =
      first = self.bump!
      first + self.value

    in_condition self =
      | self.bump! > 2 =
        true
      | _ =
        false

    in_break self =
      loop
        break self.bump!

    only_read self =
      seen = self.value
      seen + 1
```
