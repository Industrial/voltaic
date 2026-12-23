# Printing

`print` takes a string, and a string literal interpolates: a `{…}` hole holds any
expression.

```voltaic
greeting : &str -> String
greeting name = "hello, {name}"

main : ()
main =
  count = 3
  print "hello"
  print "{count} rows, {count * 2} cells"
  print "{greeting "world"}"
  ()
```
