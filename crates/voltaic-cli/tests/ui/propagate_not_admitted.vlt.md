# A propagated failure the function cannot carry

VLT0705: the call can fail, and the function around it cannot carry that.

```voltaic
parse : &str -> Result i32 String
parse text =
  | text == "1" =
    Ok 1
  | _ =
    Err $ "bad".to_string ()

total : &str -> &str -> i32
total a b = parse a + parse b

main : ()
main =
  println! \-> "{(total "1" "1")}"
  ()
```
