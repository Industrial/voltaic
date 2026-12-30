# A field's name reused by a local that a record shorthand reads

`shifted` binds a local `x`, typed so that 4.0 cannot read it as an assignment to the field (#775), which is the name of a field of `Point`, and builds a `Point`
with the shorthand `x`, which reads that local. `shadow_rename` renames the local to
`x_local` and spells the shorthand `x = x_local`, so the Rust before has `Point { x, .. }`
where the Rust after has `Point { x: x_local, .. }`: the same program, which the gate
counts as alpha-equal under the rename. The pattern `Point { y }` is the same shape on
the other side of a binding.

```voltaic
data Point
  x i64
  y i64

  shifted : Point
  shifted =
    x_local : i64 = 1
    Point {
      y = y_local,
    } = Point {
      x = x_local,
      y = 2,
    }
    Point {
      x = x_local,
      y = y_local,
    }

main : ()
main = ()
```
