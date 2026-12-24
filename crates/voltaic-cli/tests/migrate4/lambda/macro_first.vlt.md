# A macro call still spelled with `\->`

A 3.x macro's arguments open with `\->`, which is not a lambda. `macro_call` rewrites
them first (doc 139 §2.2), so the `lambda` rewrite refuses a file that still holds one: run
in the wrong order, this fixture fails rather than producing `name! -> a`.

```voltaic
main : ()
main =
  xs : Vec u32 = ([1u32, 2].iter ().map (\x -> x + 1)).collect ()
  println! \-> "{xs | ?}"
  ()
```
