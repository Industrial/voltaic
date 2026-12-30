# A predicate mixing bits and integers

VLT0801: a predicate that uses a bit operation is solved over bit-vectors, and one that
also uses integer arithmetic is refused rather than sent to a solver that would be slow
and incomplete on the mix.

```voltaic
even_small : u8 -> u8
even_small (x where x & 1 == 0 and x + 1 < 10) = x

main : ()
main = ()
```
