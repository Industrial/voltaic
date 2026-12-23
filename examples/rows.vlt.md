# Pattern rows in a ladder

A ladder's row can be a pattern test, so a ladder and a run of pattern rows are one
construct. Equations dispatch on parameters; a ladder brings the same rows into the middle
of a body. [Doc 87 §5.7](<../docs/87 - Voltaic 2 Surface Design.md>) is the design.

`describe` is a pattern equation and a catch-all.

```voltaic
describe : Option u64 -> &'static str
describe (Some _n) = "some"
describe _         = "none"
```

Rows chain, so the second is `else if let`, and a pattern test sits beside an ordinary
condition in the same ladder.

```voltaic
classify : Result u64 u64 -> u64 -> &'static str
classify held floor
  | held is Ok _n  = "ok"
  | floor > 100    = "high floor"
  | held is Err _e = "err"
  | _              = "neither"
```

A pattern binds, and the binding reaches the body.

```voltaic
doubled : Option u64 -> u64
doubled (Some n) = n * 2
doubled _        = 0

main : ()
main =
  println! \-> "{(describe (Some 1))} {(describe None)}"
  println! \-> "{(classify (Ok 1) 0)} {(classify (Err 2) 500)}"
  println! \-> "{(doubled (Some 21))}"
  ()
```
