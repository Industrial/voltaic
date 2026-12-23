# A `test` in a body

A `test` inside a function body is refused with `VLT0112`. rustc does not collect a nested
`#[test]`, so a local test would compile, read as covering `add`, and never run. A test
goes at the left margin.

```voltaic
add : i32 -> i32 -> i32
add a b = a + b

main : ()
main =
  test "adds two numbers"
    assert! \-> add 1 2 == 3
  println! \-> "{{add 1 2}}"
```
