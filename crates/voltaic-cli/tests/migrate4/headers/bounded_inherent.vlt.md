# A bound on an inherent block

`instance given <T: Clone, U> (Pair T U)` is an inherent impl with a bound,
`impl<T: Clone, U> Pair<T, U>`. Its 4.0 home is a `Self` block under `data Pair`, and 4.0
has no constrained `Self` block: the header the rewrite would write drops the bound, and a
bound written on each member would change the `impl`. So `headers` refuses the file as
manual, naming the line, rather than with the first line of Rust that differs.

```voltaic
@derive Debug Clone
pub data Pair
  pub first  t
  pub second u

instance given <T: Clone, U> (Pair T U)
  pub left : &Self -> T
  left it = it.first.clone!

  pub swap : Self -> Pair U T
  swap it = Pair first: it.second second: it.first

main =
  p = Pair first: 1 second: "x"
  print "{(.left p)}"
```
