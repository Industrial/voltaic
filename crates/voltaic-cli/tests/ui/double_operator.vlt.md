# Two operators in a row

Two binary operators in a row leave the second without a left operand: `VLT0102`, expected
an expression.

```voltaic
main : ()
main =
  println! \-> "{(1 + + 2)}"
```
