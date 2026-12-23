# A parameter named only in a refinement

`xs` appears only in the refinement of `i`, so the emitter binds it with `let _ = &xs;`
and rustc reports no unused variable.

```voltaic
clamp : &[i64] -> usize -> usize
clamp xs (i where i < xs.len) = i

main : ()
main =
  ys = [10, 20, 30]
  println! \-> "{(clamp (&ys) 1)}"
  ()
```
