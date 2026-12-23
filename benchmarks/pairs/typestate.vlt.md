# A state-indexed type

A state is a zero-sized marker, so a state-indexed type costs what the same record without
its state costs. The `.rs` half is the door with no state at all; `times_opened` compiles
to the same optimised IR.

```voltaic
@states
data DoorState
  = Open
  | Closed

data DoorState s => Door s
  opened u32

  Door Closed
    open : Self -> Door Open
    open = Door {
      opened = it.opened + 1,
    }

shut : u32 -> Door Closed
shut opened = Door {
  opened,
}

times_opened : u32 -> u32
times_opened n = (shut n).open ().opened
```
