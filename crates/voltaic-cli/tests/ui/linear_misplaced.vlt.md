# `@linear` on something other than `data`

`@linear` marks a `data` declaration and nothing else.

```voltaic
@linear
helper : u32 -> u32
helper n = n + 1

main : ()
main =
  println! \-> "{(helper 1)}"
  ()
```
