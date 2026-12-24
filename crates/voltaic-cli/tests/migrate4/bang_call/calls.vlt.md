# No-argument calls in the 3.x spelling

What `migrate4/bang_call` respells: a method, a chain, an associated function, a bare
function, a field's closure and a call inside a hole. `pair v.len () 3` is not one of them:
its `()` is a unit argument, `pair(v.len, (), 3)`, so it is left as it is.

```voltaic
data Counter
  count u64

  bump : &mut Self -> ()
  bump =
    count += 1
    ()

  current : &Self -> u64
  current = count

data Sized
  len u64

data Button
  on_click (fn() -> u64)

pair : u64 -> () -> u64 -> u64
pair a _unit b = a + b

answer : u64
answer = 42

main : ()
main =
  mut c = Counter {
    count = 0,
  }
  c.bump ()
  squared     = c.current ().pow 2
  xs          = vec! \-> 1 \-> 2
  total : u64 = xs.iter ().copied ().sum ()
  v = Sized {
    len = 3,
  }
  kept = pair v.len () 3
  s = Button {
    on_click = \-> 7,
  }
  clicked = (s.on_click) ()
  empty   = String::new ()
  n       = answer ()
  println! \-> "{squared} {total} {kept} {clicked} {empty} {n} {c.current ()}"
  ()
```
