# implicit_propagation

#332 PR 1, run. A call to a function declared `-> Result<..>` or
`-> Option<..>`, used where a plain value is needed, inside a function that
returns the same kind, propagates without a `?` (doc 95 section 1.3).

```voltaic
parse : &str -> Result i32 String
parse text =
  | text == "1" = Ok 1
  | text == "2" = Ok 2
  | _           = Err $ "bad".to_string ()

sum : &str -> &str -> Result i32 String
sum a b = Ok $ parse a + parse b

negated : &str -> Result i32 String
negated a = Ok $ -parse a

first : &str -> Option u32
first text =
  | text == "a" = Some 7
  | _           = None

both : &str -> &str -> Option u32
both a b = Some $ first a * first b

narrow : i64 -> Result i32 std::num::TryFromIntError
narrow n = n.try_into ()

widen : i64 -> Result i32 (Box (dyn std::error::Error))
widen n = Ok $ narrow n + 1

explicit : &str -> Result i32 String
explicit a = Ok $ (parse a)? + 10

main : ()
main =
  println! \-> "{(sum "1" "2" else 0)} {(sum "1" "x" else 0)}"
  println! \-> "{(negated "2" else 0)}"
  println! \-> "{(both "a" "a" else 0)} {(both "a" "b" else 0)}"
  println! \-> "{(widen 5 else e -> e.to_string ().len () as i32)} {(widen 99999999999 else e -> e.to_string ().len () as i32)}"
  println! \-> "{(explicit "1" else 0)}"
  ()
```
