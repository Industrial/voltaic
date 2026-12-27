# A `!` that negates beside a `()` call

`words` before `bang_call` ([doc 139 §2.2](<../../../../../docs/139 - Voltaic 4 Tokens.md#22-order>)):
each diff gives `!` one meaning, so `words` turns the negation into `not` before `bang_call`
writes `xs.is_empty!`. The order is for the review only: either way the result is the same.

```voltaic
main : ()
main =
  xs : Vec u32 = Vec::new ()
  empty        = !xs.is_empty ()
  print "{empty}"
  ()
```
