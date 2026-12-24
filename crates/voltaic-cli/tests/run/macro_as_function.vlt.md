# macro_as_function

#510, run. A macro is called the way a function is, by juxtaposition, and the compiler
writes the `!`: [doc 139 §7.1](<../../../../docs/139 - Voltaic 4 Tokens.md#71-the-40-spelling-and-the-recognition-rule>).
`print` lowers to `println!` at every arity, so `print "{} {}" a b` ends its line where
Rust's own `print!`, reached as `std::print`, does not. `assert` on a comparison still
becomes `assert_eq!`, a `macro_rules!` from a `rust` block is called like any other name,
`unreachable!` is the no-argument call, and a local named `format` is a function, not the
macro, because a Voltaic binding wins.

```voltaic
rust """
  macro_rules! loud {{
      ($e:expr) => {{{{
          $e + 1
      }}}};
  }}
"""

import std::fmt::Write

shout : String -> String
shout s =
  format = \t -> t + "!"
  format s

main : ()
main =
  a = 1
  b = 2
  print "{a} {b}"
  print "{} {}" a b
  std::print "no newline, "
  print "then one"
  assert_eq (a + 1) b
  assert $ a < b
  assert $ a + 1 == b
  joined = format "{a}-{b}"
  print "{joined}"
  mut text = String::new ()
  _written = write (&mut text) "square of {b}"
  print "{text}"
  xs = vec 1 2 3
  print "{xs | ?}"
  guarded =
    | a > b = unreachable!
    | _     = a + b
  print "{guarded}"
  print "{(loud a)}"
  print "{(shout "hey".to_string!)}"
  eprintln "to stderr: {a}"
  ()
```
