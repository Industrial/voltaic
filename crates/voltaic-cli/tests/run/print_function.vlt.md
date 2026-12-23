# print_function

#315: `print` is a plain function taking a string literal. It lowers to
`println!`, so the emitted Rust is what `println! \-> "..."` produced.

```voltaic
main : ()
main =
  n = 3
  print "plain"
  print "{n} rows"
  print "{{ braces }}"
  ()
```
