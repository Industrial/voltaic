# `@lazy` on a statement

`@lazy` marks a binding. On a statement that binds nothing there is no value to defer, so
the attribute is refused rather than dropped.

```voltaic
main : ()
main =
  @lazy
  println! "never deferred"
  ()
```
