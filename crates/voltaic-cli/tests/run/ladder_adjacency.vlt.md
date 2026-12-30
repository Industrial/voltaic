# ladder_adjacency

#621. Consecutive `|` rows are one ladder. A blank line, or any other
statement, between two rows ends the first ladder and starts another.

`n` is 7, so both conditions in each pair hold. The adjacent pair is one
if / else if chain and prints only its first row; the pair with a blank
line between is two independent statements and prints both.

```voltaic
main =
  n = 7

  | n > 5 = print "chained: first"
  | n > 6 = print "chained: second"

  | n > 5 = print "separate: first"

  | n > 6 = print "separate: second"

  | n > 5 = print "statement between: first"
  print "statement between: the statement"
  | n > 6 = print "statement between: second"
```
