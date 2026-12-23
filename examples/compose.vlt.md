# Composition

A composition is a lambda that applies both functions, `\s -> shout $ wrap s`, so the order
is written out. The program prints each composed result, and a composition in the wrong
order compiles and prints something else. The retired operators `>>>` and `<<<` are
`VLT0118`. [Doc 97](<../docs/97 - 99 - The Surface Contraction.md>) records the change.

```voltaic
trimmed : &str -> &str
trimmed s = s.trim ()

wrap : &str -> String
wrap s = "[{s}]"

shout : String -> String
shout s = s.to_uppercase ()
```

A type ending in three closing angles: `>>>` is still one token, and a type reads it as
three.

```voltaic
wide : Vec (Vec (Vec i32)) -> usize
wide rows = (rows.iter ().map (\r -> r.len ())).sum ()

deep : Vec (Vec (Vec i32))
deep = [[[1, 2].to_vec ()].to_vec ()].to_vec ()
```

Two method calls in one lambda lower to one method chain.

```voltaic
lengths : Vec (&str) -> usize
lengths xs = (xs.iter ().map (\s -> s.trim ().len ())).sum ()
```

A lambda states the order the calls run in.

```voltaic
best : Option (&str) -> Option usize
best v = v.map (\s -> s.to_string ().trim ().len ())

main : ()
main =
  tidy = \s -> wrap $ trimmed s
  println! \-> "{(tidy "  hi  ")}"

  forward = \s -> shout $ wrap s
  println! \-> "{(forward "  hi  ")}"
  println! \-> "{(forward "  hi  ")}"

  then_wrap = \s -> wrap $ trimmed s
  wrap_then = \s -> shout $ wrap s
  println! \-> "{(then_wrap "  hi  ")}"
  println! \-> "{(wrap_then "  hi  ")}"

  long = \s -> shout $ wrap $ trimmed s
  println! \-> "{(long "  hi  ")}"

  println! \-> "{(wide (deep ()))}"
  println! \-> "{(lengths (.to_vec ([" a ", "bb"])))}"
  println! \-> "{(.unwrap_or 0 (best (Some "  hi  ")))}"
  ()
```
