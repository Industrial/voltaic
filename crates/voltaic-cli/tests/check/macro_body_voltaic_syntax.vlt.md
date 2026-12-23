# macro_body_voltaic_syntax

#658: a bracketed macro body is copied through as Rust, so the juxtaposed
`double 1` inside it is rustc's error, not Voltaic's. The remap says where
the error is: in a macro body, which takes Rust or `\->` arguments.

```voltaic
double : i32 -> i32
double x = x * 2

main : ()
main =
  xs = vec![double 1, double 2]
  print "{xs | ?}"
  ()
```
