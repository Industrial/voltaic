# Typestate

A type indexed by a declared set of states. `@states` turns a `data` of nullary
constructors into one zero-sized struct per state and a sealed trait over them, so no
other crate can add a state.

```voltaic
@states
data DoorState
  = Open
  | Closed
```

`DoorState s =>` bounds the state parameter, which no field mentions: the struct carries
it as a `PhantomData` marker, and every literal fills it in. A member outside a state
block is generic over the state, `impl<S: DoorState> Door<S>`. Each `Door Closed` block is
one `impl Door<Closed>`, so calling `close` on a closed door is rustc's `E0599`, reported
against this file.

```voltaic
@derive Debug
data DoorState s => Door s
  name   String
  opened u32

  -- A member outside a state block is generic over the state:
  -- `impl<S: DoorState> Door<S>`.
  label : String
  label = name.clone!

  Door Closed
    open : Self -> Door Open
    open = Door
      name: it.name
      opened: it.opened + 1

  Door Open
    close : Self -> Door Closed
    close = Door name: it.name opened: it.opened

shut : String -> Door Closed
shut name = Door name: name opened: 0
```

A record pattern needs no `..` for the marker: the emitter adds it.

```voltaic
times : DoorState s => &Door s -> u32
times (Door { opened }) = *opened

main =
  door = shut $ "front".to_string!
  print "{door.label!} is closed"
  opened = door.open!
  print "{opened.label!} is open"
  closed = opened.close!
  print "{closed.label!} opened {(times (&closed))} time"
  bare = (String.new!, 0u32)
  print "{(std.mem.size_of_val (&closed) == std.mem.size_of_val (&bare))}"
```
