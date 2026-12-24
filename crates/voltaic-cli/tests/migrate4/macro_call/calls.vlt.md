# Macro calls in the 3.x spelling

What `migrate4/macro_call` respells: an argument that gains brackets, `println!` written
`print`, a nested macro, and a lambda inside an argument. A multi-line argument keeps its
3.x spelling, which the window still reads.

```voltaic
rust """
  macro_rules! loud {{
      ($e:expr) => {{{{
          $e + 1
      }}}};
  }}
"""

main : ()
main =
  a = 1
  b = 2
  println! \-> "{a} {b}"
  assert_eq! \-> a + 1 \-> b
  assert! \-> a < b
  xs = vec! \-> vec! \-> true
  ys = vec! \-> 1 \-> 2
  assert! \-> ys.iter ().all (\y -> *y > 0)
  assert_eq! \-> ys \-> [1, 2]
  n = loud! \-> a
  sum = loud! \->
    first = a * 10
    first + b
  eprintln! \-> "{xs | ?} {n} {sum}"
  ()
```
