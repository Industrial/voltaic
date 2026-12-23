# A broadcast by a number

The pair for a broadcast with a number on one side. The `.rs` half is the chain a
person writes by hand, `prices.iter().map(move |x| x * rate)`, and the generated `match`
that evaluates `rate` once must cost nothing beside it. The `move` matters to the
comparison and not to the code: a closure that borrows `rate` compiles to the same
instructions with different alias metadata.

The zip form has no pair: its `assert_eq!` carries a panic location, and the location
names the file and line it was written on, which differ between the two halves by
construction. Comparing them would need the location normalised away, and a comparison
that ignores a constant is weaker than the one this corpus asserts.

```voltaic
broadcast_scaled : &[f64] -> f64 -> f64
broadcast_scaled prices rate = (prices .* rate).sum ()
```
