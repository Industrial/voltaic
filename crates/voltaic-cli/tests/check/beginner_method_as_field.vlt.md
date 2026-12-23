# beginner_method_as_field

#649: `xs.len` reads a method like a field; rustc says the field is private. The hint says to call it.

```voltaic
main : ()
main =
  xs = [1, 2, 3] : Vec i32
  n  = xs.len
  print "{n}"
  ()
```
