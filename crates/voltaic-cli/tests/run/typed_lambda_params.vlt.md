# typed_lambda_params

A typed lambda parameter's type ends before the next parameter, the way a
constructor's juxtaposed argument types do (Industrial/voltaic#123). It used
to run on to the `->`, so `\x : u32 y -> x + y` emitted `|x: u32 y|`.

```voltaic
main : ()
main =
  first = \x : u32 y -> x + y
  println! \-> "{first 1 2}"
  both = \x : u32 y : u32 -> x * y
  println! \-> "{both 3 4}"
  mut total : Vec u32 = Vec::new ()
  push = \v : (&mut Vec u32) n : u32 -> v.push n
  push (&mut total) 5
  push (&mut total) 6
  println! \-> "{total | ?}"
  ()
```
