# wrong_state

#142: a member written under `Door Open` exists only on an open door, so
calling it on a closed one is rustc's E0599. Voltaic adds no check of its
own; the diagnostic lands on this file, with help naming the state the call
needs.

```voltaic
@states
data DoorState
  = Open
  | Closed

data DoorState s => Door s
  name String

  Door Open
    close : Self -> Door Closed
    close = Door {
      name = it.name,
    }

shut : String -> Door Closed
shut name = Door {
  name,
}

main : ()
main =
  door  = shut $ "front".to_string ()
  again = door.close ()
  println! \-> "{again.name}"
  ()
```
