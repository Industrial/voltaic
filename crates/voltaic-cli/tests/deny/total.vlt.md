# total

`total` recurses over a `Tree` along its structure, and `sums` loops until the iterator ends. Both pass the totality bound, which the deny test pins.

```voltaic
data Tree
  = Leaf
  | Node (Box Tree) u64 (Box Tree)

total : &Tree -> u64
total (Node left value right) = total left + *value + total right
total _ = 0

sums : Vec u64 -> u64
sums xs =
  mut found = 0
  mut it = xs.iter ()
  loop
    Some x = it.next () else break
    found += *x
  found
```
