# borrow_argument

Issue 593: a prefix `&` after an application head borrows, `f &(x)` is
`f(&(x))`, not `f & (x)`.

```voltaic
len_of : &String -> usize
len_of s = s.len!

main =
  x = "abc".to_string!
  n = len_of $ &(x)
  m = len_of $ &x
  print "{n} {m} {x}"
```
