# An or-pattern and a disjunction in one guard

#506: after `is`, `or` continues the pattern, so `o is None or Some 0` is one test with two
alternatives, and the `and` after it is the row's guard, whose bracketed `or` is a
disjunction. To take a disjunction whose left operand is a test, bracket the test:
`(o is Some 1 or Some 2) or late`. The first row reaches Rust as the let-chain
`if let None | Some(0) = o && (late || false)`, the second as
`matches!(o, Some(1) | Some(2)) || late`
([doc 139 §3.1](<../../../../docs/139 - Voltaic 4 Tokens.md#31-the-40-spelling-and-the-grammar>)).
The shape that runs the alternatives on into a value is refused, `ui/or_after_is.vlt.md`.

```voltaic
bucket : Option u8 -> bool -> u8
bucket o late =
  | o is None or Some 0 and (late or false) = 1
  | (o is Some 1 or Some 2) or late         = 2
  | _                                       = 0

main =
  print "{bucket None true} {bucket (Some 0) false} {bucket (Some 2) false} {bucket (Some 9) true} {bucket (Some 9) false}"
```
