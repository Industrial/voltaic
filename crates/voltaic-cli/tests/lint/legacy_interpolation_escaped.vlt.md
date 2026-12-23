# legacy_interpolation_escaped

#642: the 3.0 spellings are silent: a hole with no `#`, a literal `#{` written
`#{{`, and a raw string.

```voltaic
main : ()
main =
  name = "ada"
  print "hello {name}"
  print "a literal #{{ and a hole {name}"
  print r"hello #{name}"
  ()
```
