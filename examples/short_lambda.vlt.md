# Short lambdas

A section may leave either side of an operator open, and `(.f)` reads `f` off its
argument: it is a call when `f` is a standard method or a member the program declares, and
a field read otherwise. So `(.len)` and `(.area)` call and `(.w)` reads.

```voltaic
data Rect
  w i32
  h i32

  area : i32
  area = w * h

main : ()
main =
  xs = vec![1, 2, 3]
  rights : Vec i32 = (xs.iter ().map (+ 10)).collect ()
  lefts : Vec i32 = (xs.iter ().map (10 -)).collect ()
  words = vec!["a", "bb", "ccc"]
  lens : Vec usize = (words.iter ().map (.len)).collect ()
  texts : Vec String = (xs.iter ().map (.to_string)).collect ()
  a = Rect {
    w = 2,
    h = 3,
  }
  b = Rect {
    w = 4,
    h = 5,
  }
  rects            = vec![a, b]
  areas : Vec i32  = (rects.iter ().map (.area)).collect ()
  widths : Vec i32 = (rects.iter ().map (.w)).collect ()
  print "{rights[0]} {lefts[0]} {lens[2]}"
  print "{texts[1]} {areas[1]} {widths[0]}"
  ()
```
