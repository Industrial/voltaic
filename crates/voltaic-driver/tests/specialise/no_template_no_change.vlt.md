# no_template_no_change

Doc 103 §3: a program with no higher-kinded class is returned by the
specialiser exactly as it came in. `do .and_then` keeps its own node.

```voltaic
first_word : &str -> Option (&str)
first_word s = do .and_then
  t <- Some $ s.trim ()
  w <- ~t.split_whitespace ().next ()
  Some w

doubled : u32 -> u32
doubled n = n * 2

main : ()
main =
  println! \-> "{(first_word "  hello world  ") | ?} {(doubled 21)}"
  ()
```
