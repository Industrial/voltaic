# The retired written `move`

`move` is inferred where a closure escapes in Voltaic 4 (#519), and `x@owned` marks a
capture Voltaic cannot see. A written `move` is `VLT0118`, and `voltaic migrate`
deletes it.

```voltaic
adder : u32 -> (u32 -> u32)
adder n = move x -> x + n
```
