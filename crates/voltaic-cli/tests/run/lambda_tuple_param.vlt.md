# lambda_tuple_param

A lambda may destructure a tuple parameter: `\(a, b) -> a + b` is Rust's
`|(a, b)| a + b`. Industrial/voltaic#206.

```voltaic
sum_pairs : Vec (i32, i32) -> Vec i32
sum_pairs pairs = (pairs.into_iter ().map (\(a, b) -> a + b)).collect ()

total : Vec (i32, i32) -> i32
total pairs = pairs.into_iter ().fold 0 (\acc (a, b) -> acc + a * b)

typed : Vec (i32, i32) -> Vec i32
typed pairs = (pairs.into_iter ().map (\(a, b) : (i32, i32) -> a - b)).collect ()

main : ()
main =
  println! \-> "{(sum_pairs (vec! [(1, 2), (3, 4)])) | ?}"
  println! \-> "{(total (vec! [(1, 2), (3, 4)]))}"
  println! \-> "{(typed (vec! [(5, 2), (9, 4)])) | ?}"
  ()
```
