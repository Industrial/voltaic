# Calls and branches as parts

A set of small functions (`argued`, `branched`, `laddered`) whose bodies hold a call with arguments, a branch and a ladder. `evaluate.rs` checks the parts of each body the server can show a value for.

```voltaic
base : i32
base = 40

double : i32 -> i32
double x = x * 2

add : i32 -> i32 -> i32
add a b = a + b

argued : i32 -> i32
argued n = add (double base) n

branched : i32 -> i32
branched n =
  | n > 0 = double base
  | _     = n

laddered : i32 -> i32
laddered n =
  out =
    | n > 0 = add base 2
    | _     = double n
  out
```
