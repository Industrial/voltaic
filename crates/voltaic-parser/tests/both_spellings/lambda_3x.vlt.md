# One program, two spellings

One of a pair: `lambda_3x` and `lambda_40` spell the same program in 3.x and in 4.0, and
must parse to the same tree ([doc 139 §3.2 and §4.2](<../../../../docs/139 - Voltaic 4 Tokens.md>)).

```voltaic
twice : u32 -> u32
twice x = x * 2

shapes : Vec u32 -> u32
shapes xs =
  doubled : Vec u32 = (xs.iter ().map (\x -> x * 2)).collect ()
  summed  = xs.iter ().fold 0 (\acc x -> acc + x)
  paired  = (\(l, r) -> l + r)
  wild    = (\_ -> 0u32)
  unit    = (\() -> 1u32)
  factory = (\-> 42u32)
  typed   = (\c : char -> c.is_ascii ())
  curried = \a -> \b -> a + b
  moved   = move \x -> x + summed
  pointer = (twice : fn(u32) -> u32)
  summed
```
