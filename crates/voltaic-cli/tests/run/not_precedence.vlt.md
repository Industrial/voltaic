# `not` binds as Rust's `!` does

#506: `not` is a prefix operator, tighter than every binary operator, so `not a == b` is
`(not a) == b`, and on an integer `not` is bitwise not, as `!` is in Rust
([doc 139 §3.1](<../../../../docs/139 - Voltaic 4 Tokens.md#31-the-40-spelling-and-the-grammar>)).
A negated pattern test brackets the test, `not (x is Some _)`, and the brackets do not
reach the Rust. `and` and `or` are `&&` and `||` at their rungs, and a ladder row splits
on `and` where it splits on `&&`.

```voltaic
bucket : Option u8 -> u8
bucket o =
  | o is Some n and n > 5           = 1
  | o is Some 0 and (true or false) = 2
  | _                               = 0

main : ()
main =
  a : u8    = 5
  b : u8    = 250
  yes       = true
  no        = false
  head      = Some 3
  mask : u8 = 0b1010
  bits : u8 = 0b0110
  print "{not a == b} {not yes == no} {not (head is Some _)} {(not mask) & bits}"
  print "{yes and not no or no} {not not yes} {head is None or Some 3}"
  print "{bucket (Some 7)} {bucket (Some 0)} {bucket None}"
  ()
```
