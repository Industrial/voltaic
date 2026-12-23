# A broadcast over two arrays

The pair for a broadcast over two arrays. The `.rs` half is `std::array::from_fn` written by hand
over two borrows; the generated half puts both arrays in one `[&a, &b]` so rustc checks
their lengths match, and that binding must be free. Borrowing in the hand half matches the
generated closure's captures: indexing `a` and `b` directly compiles to the same
instructions with different alias metadata.

```voltaic
broadcast_arrays : [i32; 4] -> [i32; 4] -> [i32; 4]
broadcast_arrays a b = a .+ b
```
