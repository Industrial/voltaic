# move_thread

#519, run (doc 141 §8.2). A closure passed to `std::thread::spawn` must be `'static`, and
it only reads `n` and `label`, so it is written `move` and owns them both. Nothing here is
written `move`.

```voltaic
main =
  n      = 21
  label  = "answer".to_string ()
  handle = std::thread::spawn (-> format! "{label} {(n * 2)}")
  print "{(handle.join ().unwrap ())}"
```
