# A guard in `matches!`'s lambda form

VLT0118: `matches!` in its lambda form takes no `if` guard.

The diagnostic points at the verbatim macro, `matches!(x, Pat if guard)`.

```voltaic
data Reading
  = Level u8
  | Idle

main : ()
main =
  reading = Reading::Level 3
  high = matches! \-> reading \-> Reading::Level n if n > 1
  println! "{high}"
  ()
```
