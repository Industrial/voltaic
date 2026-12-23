# kept_type_arguments

#313: the forms with no juxtaposed spelling keep `<…>`. A `given <…>`
signature, a lifetime argument, a const-sized array and an associated-type
binding must all still parse.

```voltaic
longer : given <'a, 'b: 'a> &'a str -> &'b str -> usize
longer x y = x.len () + y.len ()

width : [u8; 3] -> usize
width xs = xs.len ()

evens : u32 -> impl Iterator<Item = u32>
evens n = (0..n).filter (\x -> x % 2 == 0)

main : ()
main =
  xs : [u8; 3] = [1, 2, 3]
  println! \-> "{(longer "ab" "cde")} {(width xs)} {(evens 10).count ()}"
  ()
```
