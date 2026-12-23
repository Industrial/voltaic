# Type arguments by juxtaposition

`Vec i32` is `Vec<i32>`. A type application is a head followed by its arguments, each a
single word or a parenthesised group, so `Map String (Vec u8)` is `Map<String, Vec<u8>>`.
It binds tighter than `->`, `,` and `+`. Type arguments in `<…>` are `VLT0118`.

```voltaic
total : Vec i32 -> i32
total xs = xs.iter ().sum ()

lengths : Vec (Vec i32) -> Vec usize
lengths rows = (rows.iter ().map (\r -> r.len ())).collect ()

first_or_none : Vec i32 -> Option i32
first_or_none xs = xs.first ().copied ()

parsed : String -> Result i32 String
parsed s = s.parse ().map_err (\e -> "{e}")

legacy : Vec i32 -> Option usize
legacy xs = Some $ xs.len ()

main : ()
main =
  nums : Vec i32         = [1, 2, 3].to_vec ()
  nested : Vec (Vec i32) = [[4, 5].to_vec ()].to_vec ()
  println! \-> "{(total (nums.clone ()))}"
  println! \-> "{((lengths (nested.clone ()))[0])}"
  println! \-> "{((first_or_none (nums.clone ())).unwrap ())}"
  println! \-> "{((parsed ("42".to_string ())).unwrap ())}"
  println! \-> "{((legacy nums).unwrap ())}"
  ()
```
