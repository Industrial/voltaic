# Three errors in one file

Three functions, each with a broken expression. Recovery reports all three, not only the
first.

```voltaic
a : ()
a =
  print "{(1 +)}"
  ()

b : ()
b =
  print "{(2 + +)}"

c : ()
c =
  print "{(3 *)}"
  ()
```
