# chain_after_arguments

#667. A deeper line that begins with `.name` continues the whole chain,
also after a link that took arguments. It used to attach to the last
argument, so `.to_uppercase ()` below was read as `"b".to_uppercase`. On
one line a `.name` glued to an argument still belongs to that argument.

```voltaic
data Point
  x i32
  y i32

main : ()
main =
  s = "banana"
  a = (s.replace "a" "b").to_uppercase ()
  b = (s.trim_start_matches (['b', 'a'])).len ()
  c = ((s.split 'n').map (\part -> part.len ())).sum () : usize
  p = Point {
    x = 3,
    y = 4,
  }
  mut seen : Vec i32 = Vec::new ()
  seen.push p.x
  print "{a} {b} {c} {seen | ?} {p.y}"
  ()
```
