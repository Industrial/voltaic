# Scope: which `=` binds and which assigns

A plain `=` reads its target by where the name is bound. At the same depth, the same
statement list, it binds a new name, a Rust shadow whose type may change; in an inner scope
over a name bound outside, it assigns to that binding, and the binding is made `let mut`.
[Doc 140 §5](<../docs/140 - 141 - What Is Implicit.md#5-511--plain--reassigns-and--is-gone>)
is the design (#511).

`rebound` rebinds at the same depth: a parameter is at the depth of the body's top level,
so `word = word.trim!` binds a new `word`, a `&str` like the first, rather than assigning.

```voltaic
rebound : &str -> usize
rebound word =
  word = word.trim!
  word.len!
```

`summed` assigns from inner scopes: the loop body changes `total` and `i`, and the closure
body changes `seen`, all bound outside them. A target that is a place, `counts[0]`, is an
assignment at any depth.

```voltaic
summed : &[i64] -> i64
summed xs =
  total  = 0
  i      = 0
  loop
    | i >= xs.len! =
      break
    total = total + xs[i]
    i = i + 1
  seen   = 0
  xs.iter!.for_each (\x ->
    seen = seen + x)
  counts = vec! [0]
  counts[0] = seen
  total + counts[0]
```

A nested block that needs its own name gives it one: `inner_n` here, where `n` would
assign the outer `n`.

```voltaic
kept : i32
kept =
  n     = 1
  inner =
    inner_n = 2
    inner_n * 10
  n + inner

main =
  print "{(rebound "  four ")} {(summed (&[1, 2, 3]))} {kept}"
```
