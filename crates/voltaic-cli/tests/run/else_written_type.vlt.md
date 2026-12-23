# else_written_type

`else` discharges a value whose type says it can be absent or can fail, where that type is written and no fallible call is on the left (#647): a binding with a written `Option` or `Result` type, and a parameter with one. The fallback form and the handler form both read it. The same `else` inside a string's hole is `else_in_string_hole.vlt`.

```voltaic
import std::collections::HashMap

first_or : Option u32 -> u32 -> u32
first_or held fallback = held else fallback

parsed : Result u32 String -> u32
parsed held = held else 0

main : ()
main =
  mut m : HashMap String u32 = HashMap::new ()
  m.insert ("a".to_string ()) 1
  held : Option u32 = (m.get "b").copied ()
  seen : Option u32 = (m.get "a").copied ()
  word : Result u32 std::num::ParseIntError = "x".parse ()
  total = 1 + (seen else 9)
  other = 0 + (held else 7)
  count = 0 + (word else e -> e.to_string ().len () as u32)
  print "{total} {other} {count} {first_or None 3} {parsed (Err ("no".to_string ()))}"
  ()
```
