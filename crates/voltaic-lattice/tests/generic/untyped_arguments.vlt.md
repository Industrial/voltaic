# untyped_arguments

A generic function's type variables are instantiated afresh at every call,
so an argument Lattice cannot type leaves the caller's ascription to fix
them, rather than meeting the callee's own `A`, `B` and `E`.

```voltaic
both : Result a e -> Result b e -> Result (a, b) e
both ma mb = Ok (ma?, mb?)

parsed : &str -> &str -> Result (u8, u8) std::num::ParseIntError
parsed x y = both (x.parse ()) $ y.parse ()

wrap : a -> Option a
wrap x = Some x

small : u8 -> Option u8
small n = wrap n

flag : bool -> Option bool
flag b = wrap b

nested n = wrap $ small n
```
