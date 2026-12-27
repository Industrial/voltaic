# A 3.x macro call holding a no-argument call

`macro_call` before `bang_call` ([doc 139 §2.2](<../../../../../docs/139 - Voltaic 4 Tokens.md#22-order>)):
`assert! \-> …` is a macro call until `macro_call` rewrites it, and only then does a glued
`name!` mean one thing, the nullary call `bang_call` writes inside it.

```voltaic
main : ()
main =
  xs : Vec u32 = Vec::new ()
  assert! \-> xs.is_empty ()
  print "{(xs.len ())}"
  ()
```
