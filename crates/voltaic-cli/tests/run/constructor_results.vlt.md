# constructor_results

#585: an unsigned function whose result is built by a user's generic
constructor, by `Vec::from` over a list or by `vec!` has a signature Lattice
can write, and rustc accepts it.

```voltaic
@derive Debug
data Boxed a = Boxed a

@derive Debug
data Pair a b = Pair a b

double : u32 -> u32
double x = x * 2

boxed x = Boxed $ double x

paired x = Pair (double x) "two"

listed x = Vec::from ([double x, 1])

made x = vec! \-> double x \-> 1

both x = Some $ Boxed $ made x

main : ()
main =
  println! \-> "{(boxed 1) | ?} {(paired 2) | ?}"
  println! \-> "{(listed 3) | ?} {(made 4) | ?} {(both 5) | ?}"
  ()
```
