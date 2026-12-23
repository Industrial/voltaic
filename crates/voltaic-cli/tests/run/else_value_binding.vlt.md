# else_value_binding

#648. A binding whose pattern is a plain name cannot be a let-else, which
needs a pattern that can fail; its `else` is the value `else`. A pattern
that can fail keeps the let-else, and a parenthesised value `else` binds
without the parentheses rustc would warn about.

```voltaic
first : &str -> Option u16
first text =
  | text == "a" = Some 7
  | _           = None

count : &[&str] -> u16
count words =
  mut total = 0
  mut it = words.iter ()
  loop
    Some word = it.next () else break
    n = first word else 1
    total += n
  total

main : ()
main =
  absent         = first "b" else 9
  present        = first "a" else 9
  mut held : u16 = first "b" else 3
  held += 1
  wrapped = (first "b" else 5)
  summed  = present + 1
  print "{absent} {present} {held} {wrapped} {summed} {count (&["a", "b"])}"
  ()
```
