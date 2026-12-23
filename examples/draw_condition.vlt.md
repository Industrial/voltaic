# Pattern tests in conditions

`e is P` tests a value against a pattern and binds what the pattern names, in a row's
condition or a guard, and lowers to Rust's `if let`. `P = e else …` is Rust's let-else.
The program prints from each case; a let-chain lowered as two nested `if`s would print
something different once an `else` is attached.
[Doc 24](<../docs/24 - 22 - Draw Arrow in Condition Position.md>) is the design.

`first_or` tests for `Some v`, a constructor applied to a sub-pattern, and returns `v`.

```voltaic
first_or : Option i32 -> i32 -> i32
first_or o fallback =
  | o is Some v =
    return v
  fallback
```

A let-chain: `o is Some v && v > 2` is one condition with two operands, and the second
reads the binding the first made. The last row belongs to the whole chain.

```voltaic
describe : Option i32 -> &'static str
describe o =
  | o is Some v && v > 2 = "big"
  | o is Some _          = "small"
  | _                    = "nothing"
```

`Some v = stack.pop () else break` as a loop's first statement drains the vector, and
lowers to `while let`.

```voltaic
total : Vec i32 -> i32
total xs =
  mut stack = xs
  mut sum   = 0
  loop
    Some v = stack.pop () else break
    sum += v
  sum
```

`P = e else …` is let-else. Its `else` must diverge, which rustc checks.

```voltaic
halve : Option i32 -> i32
halve o =
  Some v = o else return 0
  v / 2
```

A pattern test in an arm guard lowers to `if let` inside the match guard. `Some (Some v)`
needs its parentheses, since juxtaposition is left-associative.

```voltaic
unwrap_nested : Option (Option i32) -> i32
unwrap_nested o =
  | o is y && y is Some (Some v) = v
  | o is y && y is Some _        = -1
  | _                            = -2
```

A constructor pattern in an equation's parameter.

```voltaic
label : Option i32 -> &'static str
label (Some _) = "present"
label _        = "absent"
```

The parentheses are required there, since `f Some v` could be read as three patterns.

```voltaic
doubled : Option i32 -> i32
doubled (Some n) = n * 2
doubled _        = 0

main : ()
main =
  println! \-> "{(first_or (Some 7) 0)}"
  println! \-> "{(first_or None 5)}"
  println! \-> "{(describe (Some 9))}"
  println! \-> "{(describe (Some 1))}"
  println! \-> "{(describe None)}"
  println! \-> "{(total (.to_vec ([1, 2, 3])))}"
  println! \-> "{(halve (Some 10))}"
  println! \-> "{(halve None)}"
  println! \-> "{(unwrap_nested (Some (Some 4)))}"
  println! \-> "{(unwrap_nested (Some None))}"
  println! \-> "{(unwrap_nested None)}"
  println! \-> "{(label (Some 1))}"
  println! \-> "{(label None)}"
  println! \-> "{(doubled (Some 6))}"
  println! \-> "{(doubled None)}"
  ()
```
