# A construction beside `and`, and a ladder as a field's value

Two shapes the whole-corpus dry run found. A braced construction followed on its line by
`and`, which `words` wrote for `&&`, needs no brackets once it is labelled: `and` ends a
labelled construction as `&&` does, so the Rust keeps `l == Ledger { … } && …` with no
brackets added. A field whose value is a ladder begun on the line under its label keeps it
there, two columns deeper, since a ladder cannot follow `a:` on its line.

```voltaic
data Ledger
  owner u8
  cents i64

is_open : &Ledger -> bool
is_open l = l == Ledger {
  owner = 1,
  cents = 0,
} and l.cents == 0

pick : i64 -> Ledger
pick n = Ledger {
  owner = 2,
  cents =
    | n > 1 = 1
    | _     = 2,
}
```
