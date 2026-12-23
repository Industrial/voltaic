# An unproved refined construction

VLT0803: a refined type's constructor is a call the solver must prove, so `Port 0` outside
the checking constructor does not compile.

```voltaic
@voltaic::refine check = Port::parse
data Port u16 where it.0 >= 1

Port::parse : u16 -> Option Port
Port::parse n =
  | n >= 1 =
    Some $ Port n
  | _ =
    None

main : ()
main =
  zero = Port 0
  println! \-> "{zero.0}"
  ()
```
