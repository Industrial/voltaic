# mut_inferred_pattern

#518, run (doc 141 §4.2). A pattern binder with a mutating use is emitted `mut` in the
pattern: `Some v` binds the vector the ladder row then pushes to, so the arm is written
`Some(mut v)`.

```voltaic
grown : Option (Vec i32) -> usize
grown held =
  | held is Some v =
    v.push 1
    v.len ()
  | _              = 0

main =
  print "{(grown (Some (vec! [1, 2])))} {(grown None)}"
```
