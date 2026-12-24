# borrow_inferred_deref

#514, run (doc 141 §6.2's coercion row). A `String` passed bare to a `&str` parameter is
borrowed, and rustc's deref coercion takes `&String` to `&str`.

```voltaic
shout : &str -> usize
shout s = s.len ()

main =
  name : String = "voltaic".to_string ()
  print "{(shout name)}"
```
