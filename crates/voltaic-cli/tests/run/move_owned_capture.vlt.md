# move_owned_capture

#519, run (doc 141 §8.2). `name@owned` on a capture makes the closure `move` even where it
does not escape: the closure owns `name`, and the program says so where the capture is
written.

```voltaic
main =
  name  = "voltaic".to_string ()
  shout = (-> name@owned.to_uppercase ())
  print "{(shout ())}"
```
