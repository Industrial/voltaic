# The retired written `const` on a function

`const fn` is inferred for a private function that is pure, total and over primitives
(#521), so a written marker after the signature's `:` is `VLT0118`. A published function
never gets `const fn`, so a `const` on one has no Voltaic spelling and moves to a `rust`
block. A `const` constant, at module scope, local or associated, is not a marker and is
not refused here.

```voltaic
square : const u32 -> u32
square n = n * n

pub twice : const u32 -> u32
twice n = n * 2

AREA : u32 = square 4
```
