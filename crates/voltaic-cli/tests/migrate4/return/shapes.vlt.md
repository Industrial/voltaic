# The `return` shapes

A `return` already in tail position, a guard that falls back to `return` (twice in a row, the
second with a `$` in its value, one in a function that returns `()`, and one whose fallback is a block), a ladder whose rows
all exit with the rest of the body after it, a ladder nested in the row of another, and a row
that ends in `panic`, and a member of a `pub(crate) data` block. Every one is rewritten, so the
file migrates whole.

```voltaic
tail : u32 -> u32
tail n =
  m = n + 1
  return m

guards : Option u32 -> u32
guards item =
  Some value = item else return 0
  Some doubled = value.checked_mul $ value + 1 else return 1
  doubled + 1

noisy : Option u32 -> &mut Vec u32 -> ()
noisy item seen =
  Some value = item else return
  seen.push value
  seen.pop ()

ladder : u32 -> Option u32
ladder n =
  | n == 0   =
    return None
  | n == 1   = return Some 7
  | n > 1000 = panic "too big"
  m = n * 3
  Some m

nested : u32 -> u32
nested n =
  | n > 10 =
    | n > 20 = return 2
    k = n * 10
    return k
  | n == 5 = return 50
  n + 1

first_of : Vec u32 -> Result u32 String
first_of items =
  Some first = items.first () else
    count = items.len ()
    return Err $ format "none of {count}"
  Ok $ *first + 1

total : Vec u32 -> u32
total items =
  sum = 0
  mut it = items.into_iter ()
  loop
    Some x = it.next () else break
    sum += x
  | sum == 0 = return 100
  sum

pub(crate) data Meter
  reading u32

  pub(crate) capped : &Self -> u32
  capped =
    | reading > 10 =
      return 10
    reading

main : ()
main =
  mut seen : Vec u32 = Vec.new ()
  noisy (Some 4) $ &mut seen
  seen.push 8
  noisy None $ &mut seen
  println! \-> "{(tail 4)} {(guards (Some 3))} {(guards None)} {(guards (Some 4000000000))} {(seen.len ())}"
  println! \-> "{(ladder 0).unwrap_or 9} {(ladder 1).unwrap_or 9} {(ladder 2).unwrap_or 9}"
  println! \-> "{(nested 25)} {(nested 15)} {(nested 5)} {(nested 3)}"
  pair            = [1, 2].to_vec ()
  empty : Vec u32 = Vec.new ()
  println! \-> "{(total empty)} {(total pair)}"
  println! \-> "{(first_of ([4].to_vec ())).unwrap_or 0} {(first_of (Vec.new ())).unwrap_err ()}"
  high = Meter reading: 12
  low  = Meter reading: 3
  println! \-> "{(high.capped ())} {(low.capped ())}"
  ()
```
