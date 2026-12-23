# wrapped_data_positions

Doc 115 §5: a data type over a type constructor, at the positions a use of
it can stand in. `Row` keeps its second parameter as a generic of every copy,
`Twice` is a synonym whose body wraps its parameter, and the record is built
in a binding, a call's argument and a return position.

```voltaic
data Row
  value (f a)
  label String

data Pair
  left  (f u8)
  right (f u8)

type Twice a = (a, a)

total : Row Vec u8 -> u32
total row = (row.value.iter ().map (\v -> *v as u32)).sum ()

first : Row Option u8 -> u8
first row = row.value.unwrap_or (row.label.len () as u8)

doubled : u8 -> Pair Twice
doubled n = Pair {
  left = (n, n),
  right = (n + 1, n + 1),
}

spread : Pair Twice -> u8
spread pair = pair.right.0 - pair.left.1

main : ()
main =
  many : Row Vec u8 = Row {
    value = [1, 2, 3].to_vec (),
    label = "many".to_string (),
  }
  println! \-> "{many.label}"
  println! \-> "{(total many)}"
  println! \-> "{(first (Row { value = Some 7, label = "one".to_string () }))}"
  println! \-> "{(spread (doubled 4))}"
  ()
```
