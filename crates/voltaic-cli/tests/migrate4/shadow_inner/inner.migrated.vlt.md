# Inner-scope shadows, renamed before #511 makes them assign

Each function binds a name again in an inner scope over a name bound outside it, which 3.x
reads as a shadow and #511 reads as an assignment. `inner_shadow_rename` gives each inner
binding a name of its own, with every use it reaches, and the generated Rust is the same
program with that name.

`grow` rebinds in a loop body, reading the outer name in the value it binds; `pick` in a
guard row, then again at the same depth; `sum_all` inside a closure; `point` reads the
inner name through a record shorthand.

```voltaic
data Point
  x i64
  y i64

grow : i64 -> i64
grow n =
  total = 1
  loop
    total_inner = total + n
    | total_inner > 10 =
      break
  total

pick : bool -> i64
pick b =
  value = 1
  | b =
    value_inner = 2
    value_inner = value_inner * 3
    println! \-> "{value_inner}"
  value

sum_all : Vec i64 -> i64
sum_all xs =
  total = 0
  xs.iter ().for_each (\x ->
    total_inner = *x
    println! \-> "{total_inner}")
  total

point : i64 -> Point
point x =
  y = 1
  | x > 0 =
    y_inner = x
    println! \-> "{(Point { x, y = y_inner }).y}"
  Point {
    x,
    y,
  }

main : ()
main = println! \-> "{(grow 2)} {(pick true)} {(sum_all (vec! \-> 1))} {(point 3).y}"
```
