# Body shapes the inner values reach

Functions whose bodies are a branch with locals, a record literal spread over lines, and a tail expression. `evaluate.rs` checks that the server finds a value line for each shape.

```voltaic
base : i32
base = 40

data Pair
  left  i32
  right i32

shaped : i32 -> i32
shaped n =
  | n > 0 =
    nested = base + 2
    nested + n
  | _     =
    spread = Pair {
      left = base,
      right = 2,
    }
    spread.left - n

tailed : i32 -> i32
tailed n =
  ignored = n
  base + 2
```
