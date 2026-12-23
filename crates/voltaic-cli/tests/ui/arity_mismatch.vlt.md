# Equations with different arities

`add`'s signature takes two arguments and its equation binds one, so the signature and the
equation disagree about arity: `VLT0103`.

```voltaic
add : i32 -> i32 -> i32
add a =
  a
```
