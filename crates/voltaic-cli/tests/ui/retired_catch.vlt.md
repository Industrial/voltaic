# The retired `catch`

`catch` and `??` were two more spellings of `else`. `x else v` is the one spelling now,
and `x catch e -> body` is `x else e -> body`. Both retired operators are `VLT0118` and
name the replacement, and a binding named `catch` is untouched, which the first line of
the body pins.

```voltaic
fallback : &str -> i32
fallback s =
  catch = 1
  n = (s.parse () catch 0)
  m = (s.parse () ?? 0)
  catch + n + m
```
