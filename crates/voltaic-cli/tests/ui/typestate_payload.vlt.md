# A state with a payload

Each constructor of a `@states` declaration is one state, lowered to a zero-sized struct,
so it carries no fields.

```voltaic
@states
data DoorState
  = Open u8
  | Closed

main : ()
main = ()
```
