# A member's parameter named like a field

Inside a member, `count` already reads the receiver's field, so a parameter may not take
that name: a bare `count` in the body would mean two things. The compiler refuses with
`VLT0302` at the parameter and points at the field (#516).

```voltaic
data Counter
  count u32
  step  u32

  reset : &mut Self -> u32 -> ()
  reset count =
    step := count
    ()

main : ()
main = ()
```
