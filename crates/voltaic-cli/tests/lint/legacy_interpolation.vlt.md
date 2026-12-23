# legacy_interpolation

#642: a Voltaic 2 hole `#{x}` still compiles under Voltaic 3, where `{x}` is the
hole and the `#` is text, so it prints `#` and the value. `VLT1006` warns on
a string whose text has `#` immediately before a hole. It is silent on `#{{`,
which is the literal `#{`, and on raw strings.

```voltaic
main : ()
main =
  name = "ada"
  print "hello #{name}"
  print "hello #{{name}}"
  print r"hello #{name}"
  print "hello {name}"
  ()
```
