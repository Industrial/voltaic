# constructor_method_unit

Issue 586: a constructor applied to a method call with a unit argument
groups the call, `Some source.to_string ()` is `Some(source.to_string())`,
not `Some(source.to_string, ())`.

```voltaic
first : &str -> Option String
first source =
  return Some $ source.to_string ()

main : ()
main =
  got = first "hi"
  println! \-> "{got:?}"
  ()
```
