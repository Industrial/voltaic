# The implied-subject spelling

Two refined parameters whose `where` predicates name `capacity xs`, `len` and `limit`. `implied_subject.rs` parses it beside [`named`](named.vlt.md) and compares the predicates; the rule is in [doc 95](<../../../../docs/95 - 97 - Refinements.md>).

```voltaic
fill : &[i64] -> usize -> usize
fill xs (n where n <= capacity xs and n < MAX) = n

head : &[i64] -> i64
head (xs where len > 0 and len - 1 < limit) = xs[0]
```
