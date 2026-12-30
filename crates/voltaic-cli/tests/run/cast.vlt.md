# cast

Rust's `as` cast, spelled as a contextual postfix: `n as u8`.

`as` binds tighter than every binary operator and looser than unary and
application, as in Rust: `a + b as u8` is `a + (b as u8)`, and
`f x as u8` is `(f x) as u8`. A cast is the only place a conversion that
truncates is written; an ascription (`n : u8`) never converts.

```voltaic
narrow : i32 -> u8
narrow n = n as u8

widen : u8 -> u64
widen n = n as u32 as u64

double : i32 -> i32
double n = n + n

sum : i32 -> i32 -> u64
sum a b = a as u64 + b as u64

after_call : i32 -> u8
after_call n = double n as u8

negated : i32 -> u8
negated n = -n as u8

compared : i32 -> i32 -> bool
compared a b = a as i64 < b as i64

main =
  print "{(narrow 300)}"
  print "{(widen 200)}"
  print "{(sum 4 5)}"
  print "{(after_call 150)}"
  print "{(negated 1)}"
  print "{(compared 1 2)}"
```
