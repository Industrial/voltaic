# The retired written `?`

Errors propagate by default in Voltaic 4 (#513), so a `?` after a call the compiler
already propagates says nothing and is refused. `voltaic migrate` deletes it, and the Rust
keeps its `?`.

```voltaic
halved : u8 -> Option u8
halved n =
  | n % 2 == 0 = Some $ n / 2
  | _          = None

quartered : u8 -> Option u8
quartered n =
  h = (halved n)?
  halved h
```
