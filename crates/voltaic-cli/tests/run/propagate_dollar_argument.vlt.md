# propagate_dollar_argument

`scaled k $ &spelled` and `scaled k (&text)` are one call, which is what `voltaic fmt` relies on when it rewrites one spelling as the other. Under `#![voltaic::propagate]` the `?` goes on the whole call, not on `scaled k`; `doubled` shows the failing and succeeding case through `main`.


```voltaic
@!voltaic::propagate

scaled : i32 -> &str -> Result i32 String
scaled k text =
  | text == "1" = Ok k
  | _           = Err $ "bad".to_string ()

doubled : i32 -> &str -> Result i32 String
doubled k text =
  spelled = text.to_string ()
  once    = scaled k $ &spelled
  Ok $ once * 2

main : ()
main =
  println! \-> "{(doubled 3 "1" else 0)} {(doubled 3 "x" else 0)}"
  ()
```
