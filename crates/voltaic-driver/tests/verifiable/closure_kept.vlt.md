# A question mark inside a closure

`lengths` uses `?` inside a closure passed to `map`, and `first_length` uses it at the function level. `verifiable.rs` checks that the closure's `?` is left alone and the function's becomes a `match`.

```voltaic
pub lengths : &[&str] -> Option (Vec usize)
lengths words = (words.iter ().map (\w -> Some (w.len ().checked_sub 1)?)).collect ()

pub first_length : &[&str] -> Option usize
first_length words =
  all = (lengths words)?
  all.first ().copied ()

pub untouched : u32 -> u32
untouched n = n
```
