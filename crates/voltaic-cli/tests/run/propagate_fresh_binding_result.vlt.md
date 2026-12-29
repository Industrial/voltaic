# propagate_fresh_binding_result

[#765](https://github.com/Industrial/voltaic/issues/765): a binding whose only use is the tail just below it, in a function returning the same `Result`, holds that `Result`, so the call it binds keeps its value and gets no `?`: `r = parse text` then `r` returns `parse`'s `Result` as it is ([doc 140 §7.2](<../../../../docs/140 - 141 - What Is Implicit.md#72-the-lowering>)).

```voltaic
parse : &str -> Result i32 String
parse text =
  | text == "1" = Ok 1
  | _           = Err $ "bad".to_string ()

checked : &str -> Result i32 String
checked text =
  r = parse text
  r

main : ()
main =
  println! \-> "{(checked "1").is_ok ()} {(checked "2").is_ok ()}"
  ()
```
