# door

A type indexed by a declared set of states. Its fields are public, so its marker is too,
and another file or crate can build one: the literal there is filled in from this file's
sidecar.

```voltaic
@states
pub data DoorState
  = Open
  | Closed

pub data DoorState s => Door s
  pub name   String
  pub opened u32

  Door Closed
    pub open : Self -> Door Open
    open = Door {
      name = it.name,
      opened = it.opened + 1,
    }
```
