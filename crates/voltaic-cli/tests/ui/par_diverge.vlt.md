# A `par` body that may diverge

A body that may not return is refused too. `halve` recurses on `n / 2`, which is not a
structural part of `n`, so its effect row is `diverge`, and a `par` body may hold only
`panic`.

```voltaic
halve : u32 -> u32
halve n =
  | n <= 1 = 0
  | _      = 1 + halve (n / 2)

main : ()
main =
  halved = par [halve n | n in 1..5]
  println! \-> "{(.len halved)}"
  ()
```
