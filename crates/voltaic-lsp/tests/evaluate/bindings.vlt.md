# Bindings that evaluate and bindings that do not

A mix of top-level bindings for `evaluate.rs`: parameterless ones whose row allows evaluation on save (`total`, `first`, `parsed`, `long`), ones that do not (`greeting` prints, `rolled` calls `random`), and functions, which get no value at all. The tests check which of them the server runs and what it shows beside each.

```voltaic
import rand::random

const LIMIT : i32 = 10

total : i32
total = (1..=LIMIT).sum ()

first : Option i32
first = [3, 2, 1].first ().copied ()

parsed : Result i32 std::num::ParseIntError
parsed = "42".parse ()

long : String
long = "x".repeat 200

greeting : i32
greeting =
  println! \-> "hi"
  42

rolled : u8
rolled = random ()

double : i32 -> i32
double x = x * 2

main : ()
main =
  println! \-> "{total}"
  ()
```
