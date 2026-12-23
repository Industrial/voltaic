# The try operator over a result

`parse_pair` and `described` chain the try operator on `Result` values, one through `map_err`. `verifiable.rs` checks that each is lowered with the error conversion rustc inferred, and that the lowered text holds no question mark, so this page names none.

```voltaic
pub parse_pair : &str -> &str -> Result (u32, u32) std::num::ParseIntError
parse_pair a b =
  left : u32  = a.parse ()?
  right : u32 = b.parse ()?
  Ok (left, right)

pub described : &str -> Result String String
described text =
  value : u32 = (text.parse ().map_err (\e -> format! \-> "{e}"))?
  Ok $ format! \-> "{value}"
```
