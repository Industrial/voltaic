# Inferred error unions

A function with no written error type that fails in several ways gets one generated error
`enum`, named after it. `load` writes no signature at all. Its `fail` row is the union of
what its `?` sites can raise, `fail ParseError + fail RangeError + fail ParseIntError`, so
it becomes `fn load(..) -> Result<u16, LoadError>` with one variant per member, a `From`
impl per member so each `?` converts unchanged, and `Display` and `std::error::Error`.
Nothing outside `std` is used.
[Doc 105](<../docs/105 - 107 - Inferred Error Unions.md>) is the design.

```voltaic
data ParseError
  = Blank "the input is blank"

data RangeError
  = TooLarge u16 "{0} is out of range"

nonblank : &str -> Result String ParseError
nonblank text =
  | text.is_empty () = Err Blank
  | _                = Ok $ text.trim ().to_string ()

number : &str -> Result u16 std::num::ParseIntError
number text = text.parse ()

bounded : u16 -> Result u16 RangeError
bounded n =
  | n > 1000 = Err $ TooLarge n
  | _        = Ok n
```

`load` can fail three ways, and no error type is written.

```voltaic
load text =
  present = (nonblank text)?
  n       = (number $ &present)?
  m       = (bounded n)?
  Ok $ m * 2
```

With one way to fail, the error is that member's own type, and no enum is made.

```voltaic
checked n = Ok $ (bounded n)? + 1
```

A caller's union holds a callee's union as one member, `Load(LoadError)`, rather than
flattening it, so a new failure in `load` does not reorder it.

```voltaic
total text n =
  a = (load text)?
  b = (bounded n)?
  Ok $ a + b

shown : Result u16 LoadError -> String
shown r =
  | r is Ok v  = v.to_string ()
  | r is Err e = e.to_string ()

main : ()
main =
  println! \-> "{(shown (load "21"))}"
  println! \-> "{(shown (load ""))}"
  println! \-> "{(shown (load "x"))}"
  println! \-> "{(shown (load "2000"))}"
  println! \-> "{(checked 7 else 0)}"
  println! \-> "{(total "4" 3 else 0)} {(total "4" 5000 else 0)}"
  ()
```
