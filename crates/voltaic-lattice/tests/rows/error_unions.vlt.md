# Error unions

A program for `rows.rs`, which solves it with Lattice and checks the case its name gives: error unions. The test concerns the effect rows Lattice infers from a program ([doc 93](<../../../../docs/93 - 95 - Effect Rows.md>)).

```voltaic
data ParseError
  = Blank "blank"

data RangeError
  = TooLarge u16 "too large"

nonblank : &str -> Result String ParseError
nonblank text =
  | text.is_empty () = Err Blank
  | _                = Ok $ text.to_string ()

number : &str -> Result u16 std::num::ParseIntError
number text = text.parse ()

bounded : u16 -> Result u16 RangeError
bounded n =
  | n > 1000 = Err $ TooLarge n
  | _        = Ok n

load text =
  present = (nonblank text)?
  n       = (number $ &present)?
  m       = (bounded n)?
  Ok $ m * 2

checked n = Ok $ (bounded n)? + 1

total text n =
  a = (load text)?
  b = (bounded n)?
  Ok $ a + b

written : &str -> Result u16 ParseError
written text =
  present = (nonblank text)?
  Ok $ present.len () as u16

relay f n = Ok $ (f n)? + (bounded n)?
```
