# keyword_freed

The words #524, #525 and #526 took off the keyword list are names again, as
[doc 141 §5.4](<../../../../docs/141 - Names, Records and Declarations.md#54-both-spellings>)
and §6.1 say. A binding or a parameter may be called `union`, `static`, `extern`, `unsafe`,
`fn`, `impl`, `dyn`, `continue`, `with` or `return`, and each reaches rustc as `r#name` where
Rust reserves it; `with` is not Rust's, and stays bare. A word is a name wherever a name is
meant: before `=`, inside a string hole, and as an operand that a closing bracket or an
operator follows. Before a name it is still its 3.x construct, so a field called `union` is
not one of these.

```voltaic
scaled : u32 -> u32 -> u32
scaled fn impl = fn * impl

main =
  union    = 1
  static   = 2
  extern   = 3
  unsafe   = 4
  dyn      = scaled (extern) (unsafe)
  continue = union + static
  with     = (continue)
  return   = with + dyn
  print "{union} {static} {extern} {unsafe} {dyn}"
  print "{continue} {with} {return}"
```
