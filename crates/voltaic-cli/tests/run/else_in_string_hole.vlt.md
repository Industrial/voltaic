# else_in_string_hole

`else` inside a string's hole discharges a name whose type is written (#651), the same as it does bound to a name outside one (#647): a binding with a written `Option` or `Result` type, and a parameter with one.

```voltaic
import std::collections::HashMap

shown : Option u32 -> Result u32 String -> String
shown held word = "{(held else 3)}/{(word else 4)}"

main : ()
main =
  mut m : HashMap String u32 = HashMap::new ()
  m.insert ("a".to_string ()) 1
  held : Option u32 = (m.get "b").copied ()
  seen : Option u32 = (m.get "a").copied ()
  word : Result u32 std::num::ParseIntError = "x".parse ()
  print "{(held else 7)} {(seen else 9)} {(word else e -> e.to_string ().len () as u32)}"
  print "{shown None (Err ("no".to_string ()))} {shown (Some 1) (Ok 2)}"
  ()
```
