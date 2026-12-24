# dotted_column

#512: a rustc error on the third segment of a dotted path is reported at that segment's
column in the `.vlt`, though the generated Rust spells the path with `::`.

```voltaic
read : &str -> String
read path = (std.fs.read_to_strin path).unwrap_or_default!

main =
  shown = read "x"
  print "{shown}"
```
