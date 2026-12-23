# else_if_or_parens

A parenthesised `||` after an `is` test keeps its parentheses in every
condition, including the else-if rows of a ladder and the multi-line form.

```voltaic
pick : Option i32 -> bool -> bool -> i32
pick o a b =
  | o is Some 0 && (a || b)          = 1
  | o is Some n && n > 5 && (a || b) = 2
  | o is Some 3 && a && (b || a)     = 3
  | _                                = 0

chained : bool -> bool -> bool -> i32
chained flag a b =
  | !flag                        = 9
  | Some 1 is Some 1 && (a || b) = 4
  | _                            = 0

main : ()
main =
  println! \-> "{(pick (Some 0) true false)}"
  println! \-> "{(pick (Some 0) false false)}"
  println! \-> "{(pick (Some 7) false true)}"
  println! \-> "{(pick None false true)}"
  println! \-> "{(pick (Some 3) true false)}"
  println! \-> "{(chained true false true)}"
  println! \-> "{(chained true false false)}"
  ()
```
