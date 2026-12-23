# Parallel comprehensions

`par` before a list comprehension runs its body on several threads and keeps the order the
sequential comprehension would give. It lowers to `std::thread::scope` over one chunk per
available core, so the generated Rust names nothing outside `std` and needs no runtime.
The body's effect row may hold only `panic`, and `square` and `label` are pure, so both are
admitted. A body that performs io, writes through `mut`, suspends, fails or may diverge is
refused with `VLT0154`.
[Doc 108](<../docs/108 - 110 - Safe Data Parallelism.md>) is the design.

```voltaic
square : u64 -> u64
square n = n * n

label : u64 -> String
label n = format! \-> "{n}"

main : ()
main =
  -- One generator. The result is a `Vec`, in the order of `1..21`.
  squares = par [square n | n in 1..21]
  println! \-> "{squares | ?}"

  -- The same comprehension without `par` gives the same list.
  sequential = [square n | n in 1..21]
  println! \-> "{(squares == sequential)}"

  -- A guard runs on the worker, beside the element.
  odd = par [n * 3 | n in 1..21, n % 2 == 1]
  println! \-> "{odd | ?}"

  -- A second generator nests inside each worker's chunk of the first.
  pairs = par [x * y | x in 1..4, y in 1..4, x != y]
  println! \-> "{pairs | ?}"

  -- A `Vec` source is moved in, as the sequential form moves it.
  starts = [27, 97, 871] : Vec u64
  labels = par [label s | s in starts]
  println! \-> "{labels | ?}"
  ()
```
