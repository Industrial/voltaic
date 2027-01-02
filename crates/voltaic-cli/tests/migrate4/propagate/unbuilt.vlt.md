# A file that builds only armed

The shape of `examples/error_union.vlt.md` (#505): `load` writes no signature, and its
error is inferred from the call it lets propagate. Read as 3.x read it, with no
propagation, `n` is the `Result` and `load` has no type Voltaic can write, so the file does
not build at all; armed it does. It is read as already relying on #513's propagation: no
`~` is written and the file is reported for review, where the rewrite used to refuse it as a
file that does not build.

```voltaic
number : &str -> Result u16 std.num.ParseIntError
number text = text.parse!

load text =
  n = number text
  Ok $ n * 2

main : ()
main =
  | load "21" is Ok n = println "{n}"
  | _                 = ()
  ()
```
