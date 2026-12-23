# An equation binding more than its signature takes

`grow`'s signature takes one argument and its equation binds two, so the two disagree
about arity: `VLT0103`.

```voltaic
grow : f64 -> ()
grow k j =
  ()

main : ()
main =
  grow 1.0
  ()
```
