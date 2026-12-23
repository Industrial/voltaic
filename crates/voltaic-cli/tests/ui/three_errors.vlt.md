# Three errors in one file

Three functions, each with a broken expression. Recovery reports all three, not only the
first.

```voltaic
a : ()
a =
  println! \-> "{(1 +)}"
  ()

b : ()
b =
  println! \-> "{(2 + +)}"

c : ()
c =
  println! \-> "{(3 *)}"
  ()
```
