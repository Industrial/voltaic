# The same bindings after an edit

[`bindings`](bindings.vlt.md) with the list in `first` changed. `evaluate.rs` saves it over the original and checks that only the binding whose text changed is evaluated again, the others coming from the cache by content hash.

```voltaic
import rand::random

const LIMIT : i32 = 10

total : i32
total = (1..=LIMIT).sum ()

first : Option i32
first = [3, 2, 1, 0].first ().copied ()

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
