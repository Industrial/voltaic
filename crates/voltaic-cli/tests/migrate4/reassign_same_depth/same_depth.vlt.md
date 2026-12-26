# A `:=` at the same depth as its binding

`first_even` assigns `at` at the depth that bound it. Spelled `=`, the line would bind a
new `at` and the Rust would change from an assignment to a `let`, so the rewrite refuses
the file at that line and names the two fixes: move the assignment into the block that
follows it, or rebind and let `mut` be inferred. Five lines of the compiler had this
shape (doc 140 §5.4).

```voltaic
first_even : &[i64] -> usize
first_even xs =
  mut at = xs.len ()
  at := 0
  loop
    | at >= xs.len () || xs[at] % 2 == 0 =
      break
    at += 1
  at

main : ()
main = println! \-> "{(first_even (&[1, 3, 4]))}"
```
