# print_without_string

#658: `print` takes a string literal. Given a name it is a call to a
function named `print`, which rustc reports as E0423 *expected function,
found macro*. The hint spells the interpolation.

```voltaic
main : ()
main =
  line = "hello"
  print line
  ()
```
