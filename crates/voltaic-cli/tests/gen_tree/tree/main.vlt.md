# main

The root of a module tree: `module outer` declares a child file, and `main` prints a constant three modules down, `outer::inner::deepest::VALUE`.

```voltaic
module outer

main : ()
main =
  println! \-> "{outer::inner::deepest::VALUE}"
  ()
```
