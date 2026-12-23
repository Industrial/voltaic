# Operator precedence

Each binding in `main` is an arithmetic or logical expression whose value depends on how
it groups, and the comment above it gives the grouping. A wrong tree prints a wrong
number. Each operand is bound to a name before it is printed, so the operators stand on
the line rather than inside an interpolation.

```voltaic
main : ()
main =
  -- 2 + (3 * 4) = 14, not (2 + 3) * 4 = 20
  precedence = 2 + 3 * 4
  println! \-> "{precedence}"
  -- Left-associative: (10 - 3) - 2 = 5, not 10 - (3 - 2) = 9
  associativity = 10 - 3 - 2
  println! \-> "{associativity}"
  -- Parentheses override: (2 + 3) * 4 = 20
  overridden = (2 + 3) * 4
  println! \-> "{overridden}"
  -- Comparison is looser than arithmetic: (1 + 1) == 2
  compared = 1 + 1 == 2
  println! \-> "{compared}"
  -- `&&` is looser than `==`: (1 == 1) && (2 == 2)
  conjoined = 1 == 1 && 2 == 2
  println! \-> "{conjoined}"
  -- Shifts bind looser than arithmetic: 1 << (1 + 1) = 4
  shifted = 1 << 1 + 1
  println! \-> "{shifted}"
  -- Unary binds tighter than binary: (-3) + 10 = 7
  negated = -3 + 10
  println! \-> "{negated}"
  -- A typed binding, a method call, and a path
  total : i32 = 40 + 2
  println! \-> "{total}"
  println! \-> "{(.len "done")}"
  println! \-> "{(i32::max 1 9)}"
  ()
```
