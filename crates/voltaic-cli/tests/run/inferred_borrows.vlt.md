# inferred_borrows

An unsigned private function takes `&T` for a read-only non-Copy parameter,
and its call sites borrow. A borrowed parameter used as a value in a
comparison is read through (`*l == Ledger { .. }`); method calls and field
reads already auto-deref. A parameter that moves into a callee stays owned.

Industrial/voltaic#289 wave 8a.

```voltaic
@derive Debug PartialEq Eq
data Ledger
  owner String
  cents i64

label : &str -> String
label s = s.to_string ()

items : i32 -> Vec i32
items n = vec![n, 2]

is_open l = l == Ledger {
  owner = label "tom",
  cents = 0,
} && l.cents == 0

is_tom s = s == label "tom"

has_two v = v == items 1 && v.len () == 2

report l = is_open l

both s = is_tom s && s.len () == 3

pass_on s = both s && s.len () > 0

main : ()
main =
  ledger = Ledger {
    owner = label "tom",
    cents = 0,
  }
  name = label "tom"
  list = items 1
  println! \-> "{(is_open ledger)} {(is_tom name)} {(has_two list)}"
  println! \-> "{(both name)} {ledger.cents} {name.len ()} {list.len ()}"
  println! \-> "{(report ledger)} {(pass_on name)}"
  ()
```
