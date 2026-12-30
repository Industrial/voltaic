# Inferred error unions

A function with no written error type that fails in several ways gets one generated error
`enum`, named after it. `load` writes no signature at all. Its `fail` row is the union of
what its fallible calls can raise, `fail ParseError + fail RangeError + fail ParseIntError`,
and each call passes its error up with no mark, so it becomes
`fn load(..) -> Result<u16, LoadError>` with one variant per member, a `From` impl per
member so each propagated error converts unchanged, and `Display` and `std::error::Error`.
Nothing outside `std` is used.
[Doc 105](<../docs/105 - 107 - Inferred Error Unions.md>) is the design.

```voltaic
data ParseError
  = Blank "the input is blank"

data RangeError
  = TooLarge u16 "{0} is out of range"

nonblank : &str -> Result String ParseError
nonblank text =
  | text.is_empty! = Err Blank
  | _              = Ok $ text.trim!.to_string!

number : &str -> Result u16 std.num.ParseIntError
number text = text.parse!

bounded : u16 -> Result u16 RangeError
bounded n =
  | n > 1000 = Err $ TooLarge n
  | _        = Ok n
```

`load` can fail three ways, and no error type is written.

```voltaic
load text =
  present = nonblank text
  n       = number $ &present
  m       = bounded n
  Ok $ m * 2
```

With one way to fail, the error is that member's own type, and no enum is made.

```voltaic
checked n = Ok $ bounded n + 1
```

A caller's union holds a callee's union as one member, `Load(LoadError)`, rather than
flattening it, so a new failure in `load` does not reorder it. The call to `load` needs no
`?` although `load`'s own type is inferred: a function with no written return type whose
tails build `Ok` or `Err` is known to fail, so its calls propagate like a signed
function's (#784).

```voltaic
total text n =
  a = load text
  b = bounded n
  Ok $ a + b

shown : Result u16 LoadError -> String
shown r =
  | r is Ok v  = v.to_string!
  | r is Err e = e.to_string!

main =
  print "{(shown (load "21"))}"
  print "{(shown (load ""))}"
  print "{(shown (load "x"))}"
  print "{(shown (load "2000"))}"
  print "{(checked 7 else 0)}"
  print "{(total "4" 3 else 0)} {(total "4" 5000 else 0)}"
```
