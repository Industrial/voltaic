# A member reading its fields by name

`count` and `step` are read in `bump` by their bare names, and #516's semantic token marks
each such read as a `property`, so it looks different from `by`, which is a parameter. The
declarations of the fields are not reads and keep their ordinary colour.

```voltaic
data Counter
  count u32
  step  u32

  bump : &mut Self -> u32 -> ()
  bump by =
    count += by * step
    ()

main : ()
main = ()
```
