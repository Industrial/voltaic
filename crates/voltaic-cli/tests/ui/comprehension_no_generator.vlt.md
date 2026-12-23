# A comprehension with no generator

A comprehension with a guard and no generator used to lower to a one-element array,
dropping the guard. It is refused.

```voltaic
main : ()
main =
  n = 3
  kept = [n | n > 2]
  print "{kept | ?}"
  ()
```
