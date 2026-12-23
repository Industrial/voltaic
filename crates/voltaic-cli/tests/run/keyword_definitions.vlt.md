# keyword_definitions

Definitions named after Rust keywords that Voltaic does not reserve. Each
must reach rustc as `r#name` where it is defined and wherever it is used:
a function and its parameters, a record's fields, a class method, an
inherent method, a lambda parameter and a loop binder. `struct`, `enum`,
`trait` and `await` are Rust's but no longer Voltaic's, so they are names
here too.

```voltaic
data Holder
  ref  u32
  box  u32
  enum u32

  trait : u32
  trait = ref * enum

  Producer
    yield : u32
    yield = ref + box

class Producer
  yield : &Self -> u32

match : u32 -> u32 -> u32
match struct await = struct * 10 + await

main : ()
main =
  held = Holder {
    ref = 2,
    box = 3,
    enum = 4,
  }
  println! \-> "{(held.yield ())}"
  println! \-> "{(held.trait ())}"
  println! \-> "{(match 4 2)}"
  doubled : Vec u32 = ([1, 2, 3].iter ().map (\gen -> gen * 2)).collect ()
  mut total         = 0
  mut it = doubled.into_iter ()
  loop
    Some let = it.next () else break
    total += let
  println! \-> "{total}"
  ()
```
