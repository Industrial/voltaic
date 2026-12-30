# A ladder inside a match arm

A ladder whose first row tests a pattern is a `match`, and a ladder nested in one of its
rows is that arm's value. The emitter writes the inner `if … else` across several lines
even when it is short: rustfmt keeps a short `if` on one line as a function's tail, but
expands it as the sole expression of a match arm's block, and the generated Rust has to be
rustfmt-clean (#790).

```voltaic
head_if_even : &[u64] -> Option u64
head_if_even xs =
  | xs.first! is Some head =
    | *head % 2 == 0 = Some $ *head
    | _              = None
  | _                      = None

labelled : Option u64 -> &'static str
labelled held =
  | held is Some n =
    | n > 10 = "big"
    | _      = "small"
  | _              = "none"

main : ()
main =
  print "{(head_if_even (&[1, 4, 5])).unwrap_or 0} {(head_if_even (&[4, 5])).unwrap_or 0} {(head_if_even (&[])).unwrap_or 0}"
  print "{labelled (Some 20)} {labelled (Some 2)} {labelled None}"
```
