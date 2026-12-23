# plain_locals

A type flows through a plain binding and through a `case`, in a file with
no higher-kinded class.

Industrial/voltaic#202, found by #198 and #200. Lattice's plain walk bound
no locals and did not walk `case`, so `moved` reached `?6 -> usize`,
`shorter` and `bound` reached two holes, and the build refused each with
"cannot infer a signature".

```voltaic
keep : &str -> usize
keep name = name.len ()

moved name =
  held = name
  keep held

shorter name =
  | keep name > 3 is true  = keep name
  | keep name > 3 is false = 0

bound name =
  held = name
  keep held

main : ()
main =
  println! \-> "{(moved "abc")}"
  println! \-> "{(shorter "abcde")}"
  println! \-> "{(bound "ab")}"
  ()
```
