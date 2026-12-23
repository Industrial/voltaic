# short_lambdas

#316, run. `_` stands for the one argument of a section on either side of
an operator, `(.f)` is a method call when `f` is a std method or a member
the program declares, and a field read otherwise.

```voltaic
data Rect
  w i32
  h i32

area : &Self -> i32
area (it Rect) = it.w * it.h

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
  rects           = vec![a, b]
  areas : Vec i32 = (rects.iter ().map (.area)).collect ()
  ws : Vec i32    = (rects.iter ().map (.w)).collect ()
  println! \-> "{rights[0]} {lefts[0]} {lens[2]} {texts[1]} {areas[1]} {ws[0]}"
  ()
```
