# Equations and guards

A function can be several equations, each matching its parameters against patterns, and
an equation can end in a ladder of `|` guards. They lower to one `match`. The program
prints a word per case, so a ladder lowered to the wrong chain prints the wrong word.
[Doc 18 §2.3](<../docs/18 - Haskell.md>) specifies them.

`tier` is a ladder, with `_` as the final catch-all, the same wildcard a pattern row and a
parameter pattern use.

```voltaic
tier : u64 -> &'static str
tier spend
  | spend > 10_000 = "platinum"
  | spend > 1_000  = "gold"
  | _              = "basic"
```

Several equations, each with a short body on the `=` line.

```voltaic
fib : u64 -> u64
fib 0 = 0
fib 1 = 1
fib n = fib (n - 1) + fib (n - 2)
```

A pattern equation and a ladder on the same function: the ladder lands inside the
equation's `match` arm. A comment or an attribute above a later equation lands on its arm.

```voltaic
step : u64 -> u64
step 0 = 0
@allow unused_variables
step n
  | n > 100 = 100
  | _       = n
```

The equations bind `a` in different positions, so neither Rust parameter takes the name.

```voltaic
pick : u64 -> u64 -> u64
pick a 0 = a
pick 0 a = a
pick _ _ = 0

main : ()
main =
  println! \-> "{(tier 50_000)}"
  println! \-> "{(tier 5_000)}"
  println! \-> "{(tier 10)}"
  println! \-> "{(fib 10)}"
  println! \-> "{(step 0)}"
  println! \-> "{(step 500)}"
  println! \-> "{(step 7)}"
  println! \-> "{(pick 3 0)}"
  println! \-> "{(pick 0 4)}"
  ()
```
