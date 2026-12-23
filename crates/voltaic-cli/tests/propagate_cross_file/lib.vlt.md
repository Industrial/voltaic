# lib

The library whose signatures the other files read: `parse_num` returns a `Result`, and `first_char` an `Option`.

```voltaic
pub parse_num : &str -> Result i32 String
parse_num text =
  | text == "1" = Ok 1
  | _           = Err $ "bad".to_string ()

pub first_char : &str -> Option char
first_char text = text.chars ().next ()
```
