# A checking constructor of the wrong type

VLT0804: the checking constructor must return `Option Port` or `Result Port _`, so that a
value it refuses never becomes a `Port`.

```voltaic
@voltaic::refine check = Port::clamp
data Port u16 where it.0 >= 1

Port::clamp : u16 -> Port
Port::clamp n =
  | n >= 1 =
    Port n
  | _ =
    Port 1

main : ()
main =
  one = Port::clamp 0
  println! \-> "{one.0}"
  ()
```
