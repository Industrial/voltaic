# ascription_does_not_convert

An ascription pins a type; it never inserts a conversion (#133).

`n : u8` on an `i32` is rustc's `E0308`, and the spelling that converts is
`n as u8`. A truncating conversion conjured out of an ascription would be a
silent lossy one, so Voltaic leaves the mismatch for rustc to report.

Like `immutable_assignment.vlt`, this is here and not in `tests/ui/`: that
harness runs `voltaic build`, which never invokes rustc.

```voltaic
narrow : i32 -> u8
narrow n = n : u8

main : ()
main =
  println! \-> "{(narrow 300)}"
  ()
```
