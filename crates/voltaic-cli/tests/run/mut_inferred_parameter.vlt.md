# mut_inferred_parameter

#518, run (doc 141 §4.2). A parameter with a mutating use is emitted `mut name: T`: `xs`
holds its `Vec` and has `push` called on it, and `n` is counted down by a compound
assignment. Nothing here is written `mut`.

```voltaic
padded : Vec i32 -> usize -> Vec i32
padded xs n =
  loop
    | n == 0 =
      break
    xs.push 0
    n -= 1
  xs

main =
  ys = padded (vec! [7]) 2
  print "{ys:?}"
```
