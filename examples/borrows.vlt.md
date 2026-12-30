# Borrowed parameters

An unsigned private function takes `&T` for a parameter it only reads and that is not
`Copy`, and its call sites borrow. A borrowed parameter used as a value in a comparison is
read through (`*l == Ledger { .. }`); method calls and field reads auto-deref already. A
parameter that moves into a callee stays owned.
[Doc 94](<../docs/94 - 96 - Mode Inference.md>) is the design.

```voltaic
@derive Debug PartialEq Eq
data Ledger
  owner String
  cents i64

label : &str -> String
label s = s.to_string!

items : i32 -> Vec i32
items n = vec![n, 2]

is_open l = l == Ledger owner: (label "tom") cents: 0 and l.cents == 0

is_tom s = s == label "tom"

has_two v = v == items 1 and v.len! == 2

report l = is_open l

both s = is_tom s and s.len! == 3

pass_on s = both s and s.len! > 0

main =
  ledger = Ledger
    owner: label "tom"
    cents: 0
  name = label "tom"
  list = items 1
  print "{(is_open ledger)} {(is_tom name)} {(has_two list)}"
  print "{(both name)} {ledger.cents} {name.len!} {list.len!}"
  print "{(report ledger)} {(pass_on name)}"
```
