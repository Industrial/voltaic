# mut_inferred_through

#788, run. Three uses that need a binding `mut` and wrote none: a `&raw mut` of it, a
pattern with a `ref mut` binder over it, and `as_mut` on a `Pin` it holds, which takes
`&mut self`. Each binding becomes `let mut`.

```voltaic
import std.pin.Pin

through_raw : u64 -> u64
through_raw start =
  n = start
  p = &raw mut n
  v = rust
    unsafe { *p }
  v + 1

grow : String -> String
grow s =
  t = (s, 1)
  (ref mut a, _) = t
  a.push_str "!"
  t.0

pinned : i32
pinned =
  boxed = Box.pin 4
  inner : Pin (&mut i32) = boxed.as_mut!
  *inner

main =
  print "{(through_raw 41)} {(grow "hey".to_string!)} {pinned}"
```
