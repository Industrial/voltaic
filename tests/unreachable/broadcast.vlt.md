# Broadcasting

The broadcast operators are removed in Voltaic 4 by #536's census
(`docs/CONSTRUCT_CENSUS.md`): nothing outside this example used one. This program must
fail, which it does at its first `.*` with `VLT0118`. The nearest form is the iteration
each lowered to, `xs.iter!.zip ys.iter!` mapped with the operator, written by hand, since
the lowering depended on types (`docs/DECLINED.md`).

What follows is the example the construct had.

`.+ .- .* ./` apply an arithmetic operator element by element. Lattice reads both
operands' types and picks the lowering, and a broadcast it cannot type is refused.
[Doc 108](<../../docs/108 - 110 - Safe Data Parallelism.md>) is the design.

Two slices or `Vec`s zip. An `assert_eq!` on the lengths comes first, since `zip` alone
would drop the longer side's tail, so this function's effect row says `panic`. The result
is an iterator, which the caller collects or sums.

```voltaic
revenue : &[f64] -> &[f64] -> f64
revenue prices quantities = (prices .* quantities).sum ()

spread : Vec i64 -> Vec i64 -> Vec i64
spread highs lows = (highs .- lows).collect ()
```

A number on one side maps over the other.

```voltaic
discounted : &[f64] -> f64 -> Vec f64
discounted prices rate = (prices .* rate).collect ()

reciprocals : &[f64] -> Vec f64
reciprocals xs = (1.0 ./ xs).collect ()
```

Two arrays build an array with `std::array::from_fn`. A length mismatch is a rustc error
reported against this file.

```voltaic
summed : [i32; 3] -> [i32; 3] -> [i32; 3]
summed a b = a .+ b

tripled : [i32; 3] -> [i32; 3]
tripled a = a .* 3

main : ()
main =
  println! \-> "{(revenue (&[1.5, 2.0]) (&[2.0, 3.0]))}"
  println! \-> "{(spread (vec! [10, 20]) (vec! [3, 5])) | ?}"
  println! \-> "{(discounted (&[10.0, 20.0]) 0.5) | ?}"
  println! \-> "{(reciprocals (&[2.0, 4.0])) | ?}"
  a = [1, 2, 3]
  b = [10, 20, 30]
  println! \-> "{(summed a b) | ?}"
  println! \-> "{(tripled a) | ?}"
  ()
```
