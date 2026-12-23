# The negative case

The negative case. An IR comparison that passes on every pair cannot tell a free lowering
from a vacuous comparison, so this pair is deliberately not equivalent: the hand-written
side clones and the Voltaic side does not. If the comparison calls these identical, it is
comparing nothing.

The function is named after the pair, as every pair's is, so the comparison finds a real
body to compare rather than an empty one.

```voltaic
unequal : Vec String -> usize
unequal xs = xs.len ()
```
