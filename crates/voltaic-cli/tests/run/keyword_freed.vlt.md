# keyword_freed

The words #524, #525 and #526 took off the keyword list are names again, as
[doc 141 §5.4](<../../../../docs/141 - Names, Records and Declarations.md#54-both-spellings>)
and §6.1 say. A binding or a parameter may be called `union`, `static`, `extern`, `unsafe`,
`fn`, `impl`, `dyn`, `continue`, `with`, `return`, `deriving` or `instance`, and each reaches rustc as `r#name` where
Rust reserves it; `with`, `deriving`, `instance` and `union` are not Rust's, and stay bare. A word is a name wherever a
name is meant: before `=`, inside a string hole, and as an operand that a closing bracket or an
operator follows. The words #524 and #525 retired are names in more places still, because
their construct can stand in so few: `extern` is a marker only before its ABI string,
`unsafe` only where a 3.x `unsafe` began, `impl` and `dyn` only where a type begins, and
`union` and `static` only at the left margin. So `scaled extern unsafe` and `scaled dyn impl`
are calls, and a field may be called `union` or `static`.

```voltaic
data Cell
  union  u32
  static u32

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
  deriving = (return) * 2
  print "{union} {static} {extern} {unsafe} {dyn}"
  instance = deriving + 1
  print "{continue} {with} {return} {deriving} {instance}"
  impl = scaled extern unsafe
  fn   = scaled dyn impl
  cell = Cell union: impl static: dyn
  print "{impl} {fn} {cell.union} {cell.static}"
```
