# row_body_pattern_test

A row whose last condition operand is plain may have a pattern test for its body, written bare (Industrial/voltaic#675): the parser's look-ahead for `is` stops at the row's `=`, so the body's `is` is not taken for the condition's. `ladder` is a plain ladder in statement position, `guarded` an equation guard, and `kind` rows that all test one scrutinee, which lower to a `match`.

```voltaic
ladder : u32 -> Option u32 -> bool
ladder n found =
  shown =
    | n > 1 = found is Some _
    | _     = false
  shown

guarded : bool -> Option u32 -> bool
guarded a found
  | a && !found.is_none () = found is Some 3
  | a                      = found is None
  | _                      = false

kind : Option u32 -> Option u32 -> bool
kind found other =
  | found is Some n && n > 1 = other is Some _
  | found is Some _          = other is None
  | _                        = false

main : ()
main =
  println! \-> "{(ladder 2 (Some 1))} {(ladder 2 None)} {(ladder 0 (Some 1))}"
  println! \-> "{(guarded true (Some 3))} {(guarded true None)} {(guarded false None)}"
  println! \-> "{(kind (Some 2) (Some 0))} {(kind (Some 1) None)} {(kind (Some 2) None)} {(kind None None)}"
  ()
```
