# else_if_or_parens

A parenthesised `||` after an `is` test keeps its parentheses in every
condition, including the else-if rows of a ladder and the multi-line form.

```voltaic
pick : Option i32 -> bool -> bool -> i32
pick o a b =
  | o is Some 0 and (a or b)           = 1
  | o is Some n and n > 5 and (a or b) = 2
  | o is Some 3 and a and (b or a)     = 3
  | _                                  = 0

chained : bool -> bool -> bool -> i32
chained flag a b =
  | not flag                      = 9
  | Some 1 is Some 1 and (a or b) = 4
  | _                             = 0

main =
  print "{(pick (Some 0) true false)}"
  print "{(pick (Some 0) false false)}"
  print "{(pick (Some 7) false true)}"
  print "{(pick None false true)}"
  print "{(pick (Some 3) true false)}"
  print "{(chained true false true)}"
  print "{(chained true false false)}"
```
