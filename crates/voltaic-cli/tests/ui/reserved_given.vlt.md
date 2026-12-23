# The reserved word `given`

`given` introduces a signature's constraints, so it is reserved: a binding or a parameter
named `given` is VLT0114 with a hint, not a generic parse error about an expression or a
parameter name.

```voltaic
pick given = given

main : ()
main =
  given = 2
  println! \-> "{given}"
```
