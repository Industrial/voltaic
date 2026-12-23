# A cycle among `where` bindings

A cycle among `where` bindings has no order to emit, so it is refused. Haskell accepts `a
= b + 1; b = a + 1` and diverges at run time. A binding in a cycle has no parameters,
since one with parameters is a nested function and order-independent; the help says to
give one of them a parameter, which makes the cycle recursion.

```voltaic
f : u64 -> u64
f n = a
  where
    a = b + n
    b = a + 1
```
