# A body that ends in a statement returns `()`

[Doc 139 §5.1](<../../../../docs/139 - Voltaic 4 Tokens.md#51-the-40-spelling-and-the-tail-rule>)'s
tail rule: a body whose last line is a statement returns `()`, and one whose last line is
an expression returns its value. So `main` needs no signature and no closing `()` line,
and neither does a function ending in a binding, an assignment or a call that gives `()`.
`main` itself ends in a `loop` left by `break`, which is `()` too. A function ending in a
value still returns it.

```voltaic
show : &str -> ()
show text = print "{text}"

bound : i32 -> ()
bound n =
  _doubled = n * 2

counted : &mut i32 -> ()
counted n =
  *n += 1

total : i32 -> i32 -> i32
total a b =
  sum = a + b
  sum

main =
  show "shown"
  bound 3
  mut n = 1
  counted $ &mut n
  print "counted {n}"
  t = total 2 3
  print "total {t}"
  loop
    | n == 0 = break
    print "at {n}"
    n -= 1
```
