# A file both readings build

`run` discards what `checked n` returns. Read as 3.x read it, with no
`@!voltaic::propagate`, that is `let _ = checked(n);`, which rustc accepts; read as 4.0
reads it, the call propagates, `let _ = checked(n)?;`, which rustc accepts too. Nothing in
the file says which one it was written for, so `propagate` writes no `~`, which would fix
the 3.x reading on a file that may already mean the 4.0 one, and reports the file for
review instead.

```voltaic
checked : i32 -> Result () String
checked n =
  | n >= 0 = Ok ()
  | _      = Err $ "negative".to_string!

run : i32 -> Result i32 String
run n =
  _ = checked n
  Ok $ n * 2

main : ()
main =
  | run 2 is Ok n = println "{n}"
  | _             = ()
  ()
```
