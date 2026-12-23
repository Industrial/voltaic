# plain_sites

A type flows through a `where` binding, an `if … is` pattern and a lambda
body, in a file with no higher-kinded class.

Industrial/voltaic#204, the follow-up of #202. Lattice's plain walk bound
locals in a block's bindings and walked `case`, but left these three sites
to the wider walk, so `whered`, `tested` and `lambda_bound` each reached
holes and the build refused them with "cannot infer a signature".

```voltaic
keep : &str -> usize
keep name = name.len ()

whered name = held
  where
    held = keep name

pair : u32 -> (u32, bool)
pair n = (n, n > 2)

tested n =
  | pair n is (m, true) = m
  | _                   = 0

lambda_bound name =
  check = \extra ->
    held = name
    keep held + extra
  _ = check 1
  name

main : ()
main =
  println! \-> "{(whered "abc")}"
  println! \-> "{(tested 5)}"
  println! \-> "{(lambda_bound "ab")}"
  ()
```
