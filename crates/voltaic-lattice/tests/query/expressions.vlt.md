# Expressions

A program for `query.rs`, which solves it with Lattice and checks the case its name gives: expressions. The test concerns the query layer over Lattice's solved judgements ([doc 109](<../../../../docs/109 - 111 - The Query Layer.md>)).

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
