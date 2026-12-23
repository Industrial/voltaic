# A field under a state block

A field exists in every state of a state-indexed type. One written under a state block
would exist in that state only, which v1 refuses.

```voltaic
@states
data DoorState
  = Open
  | Closed

data DoorState s => Door s
  name String

  Door Open
    draught u8

main : ()
main = ()
```
