# assignment_value_type

An assignment constrains its value to the type of its target.

Industrial/voltaic#423. Lattice typed neither side of an assignment unless
the program declared a higher-kinded class, so a parameter used only as an
assignment's value stayed a hole and an unsigned member failed VLT0128
"cannot infer a signature". `scale`, `reset` and `grow` have no written
signature; `k` reaches its type through `*=`, `:=` and `+=` alone.

```voltaic
data Sq
  side u32

  scale k =
    side *= k
    ()

  reset k =
    side := k
    ()

grow (it Sq) k =
  it.side += k
  ()

main : ()
main =
  mut s = Sq {
    side = 3,
  }
  (&mut s).scale 4
  println! \-> "{s.side}"
  (&mut s).reset 5
  println! \-> "{s.side}"
  (&mut s).grow 2
  println! \-> "{s.side}"
  ()
```
