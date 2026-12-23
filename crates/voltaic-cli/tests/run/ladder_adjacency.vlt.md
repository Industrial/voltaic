# ladder_adjacency

#621. Consecutive `|` rows are one ladder. A blank line, or any other
statement, between two rows ends the first ladder and starts another.

`n` is 7, so both conditions in each pair hold. The adjacent pair is one
if / else if chain and prints only its first row; the pair with a blank
line between is two independent statements and prints both.

```voltaic
main : ()
main =
  n = 7

  | n > 5 = println! \-> "chained: first"
  | n > 6 = println! \-> "chained: second"

  | n > 5 = println! \-> "separate: first"

  | n > 6 = println! \-> "separate: second"

  | n > 5 = println! \-> "statement between: first"
  println! \-> "statement between: the statement"
  | n > 6 = println! \-> "statement between: second"
  ()
```
