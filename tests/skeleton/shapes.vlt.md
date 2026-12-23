# Skeleton shapes

One function per skeleton shape. `shapes.json` is the skeleton `voltaic build` writes for
this file, and `shapes.txt` is what `voltaic explain` prints for `main`. [Doc
120](<../../docs/120 - 122 - Program Skeleton.md>) is the design.

```voltaic
double : u32 -> u32
double n = n * 2

twice : (u32 -> u32) -> u32 -> u32
twice f x = f $ f x

classify : u32 -> u32
classify n =
  | n is 0 = double 1
  | _      = double n

total : Vec u32 -> u32
total xs =
  mut sum = 0
  mut it = xs.into_iter ()
  loop
    Some x = it.next () else break
    sum += double x
  sum

hatched : u32
hatched = rust
  [1u32, 2, 3].iter().copied().max().unwrap_or(0)

main : ()
main =
  scaled = twice double 3
  shown  = \v -> double v
  picked =
    | scaled > 10 = classify scaled
    | _           = shown scaled
  println! \-> "{(total (vec! \-> picked \-> hatched))}"
  ()
```
