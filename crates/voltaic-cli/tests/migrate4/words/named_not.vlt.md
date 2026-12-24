# A name spelled `not`

Step 1 of the `words` rewrite: 4.0 reserves `and` and `not`, and a renamed `r#not` reaches
the Rust as `r#not`, so no rename is byte-identical. The rewrite refuses the file, naming
the line, and the rename is manual.

```voltaic
main : ()
main =
  not = true
  print "{not}"
  ()
```
