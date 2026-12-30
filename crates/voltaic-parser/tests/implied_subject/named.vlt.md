# The named spelling

The counterpart of [`implied`](implied.vlt.md), which `implied_subject.rs` parses and compares predicate by predicate with it. The rule is in [doc 95](<../../../../docs/95 - 97 - Refinements.md>).

```voltaic
fill : &[i64] -> usize -> usize
fill xs (n where n <= capacity xs and n < MAX) = n

head : &[i64] -> i64
head (xs where len > 0 and len - 1 < limit) = xs[0]
```
