# A state-indexed type with several constructors

A state-indexed type is one record. A choice between constructors has nowhere to carry the
state marker.

```voltaic
@states
data DoorState
  = Open
  | Closed

data DoorState s => Door s
  = Wooden
  | Glass

main : ()
main = ()
```
