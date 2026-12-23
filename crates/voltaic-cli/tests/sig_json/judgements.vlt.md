# judgements

One declaration for each judgement `voltaic sig --json` reports: a `Counter` with a mutating member, `scaled` with its signature, `applied` without one, an effectful `greet`, and `parsed`, which can fail.

```voltaic
data Counter
  count u64

  pub bump : ()
  bump =
    count += 1
    ()

pub scaled : u64 -> u64 -> u64
scaled factor n = factor * n

applied n = scaled n 4

greet : &str -> ()
greet name =
  println! \-> "hello {name}"
  ()

parsed : &str -> Result u64 String
parsed text =
  value = (text.parse ().map_err (\e -> format! \-> "{e}"))?
  Ok value

shown : &str -> Result u64 String
shown text =
  value = (parsed text)?
  println! \-> "{value}"
  Ok value
```
