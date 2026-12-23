# Items that emit no Rust

A pattern synonym and an operator declaration are erased: `Origin` is replaced by `(0, 0)`
where it is used and `<+>` becomes a call. With no comment above them they leave no text,
so the generated file must not keep a blank line for each (#674).

```voltaic
pattern Origin = (0, 0)

infixl 6 <+> = add

add : i32 -> i32 -> i32
add a b = a + b

describe : (i32, i32) -> &'static str
describe Origin = "origin"
describe _      = "elsewhere"

main : ()
main =
  sum = 1 <+> 2
  println! \-> "{(describe (0, 0))} {(describe (1, 2))} {sum}"
  ()
```
