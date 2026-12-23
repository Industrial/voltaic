# `ref` binders

Rust's `ref` and `ref mut` pattern binders. `ref` is not reserved: it is a binder marker
only where a pattern starts with `ref` followed by a name, or `ref mut` and a name, so a
variable called `ref` elsewhere is unaffected.

```voltaic
len_of : (String, u32) -> usize
len_of pair =
  (ref a, _) = pair
  a.len ()

grow : String -> String
grow s =
  mut t          = (s, 1)
  (ref mut a, _) = t
  a.push_str "!"
  t.0

main : ()
main =
  println! \-> "{(len_of (String::from "abc", 1))}"
  println! \-> "{(grow (String::from "hey"))}"
  ()
```
