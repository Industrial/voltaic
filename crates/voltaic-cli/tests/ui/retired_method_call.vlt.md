# Rust's adjacent method call

`VLT0115`: Rust's adjacent method call, `s.len(1)`. Voltaic's application is
juxtaposition, `s.len 1`, with no parentheses and no commas, so a parenthesised argument
list glued to the name is refused. The refusal looks at adjacency alone, so `.contains
p.name (&text)`, where the `(` opens the next argument, is unaffected.

```voltaic
main : ()
main =
  s = String::new ()
  d = s.len(1)
  println! \-> "{d}"
  ()
```
