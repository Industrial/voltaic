# Tests

`test "description"` declares a test, and its body is a run of assertions. The description
becomes the test's name as a slug. The tests are compiled and run, so an assertion lowered
to the wrong macro would pass where it should fail.
[Doc 03 §15](<../docs/03 - Voltaic Surface Design.md>) is the design.

```voltaic
add : i32 -> i32 -> i32
add a b = a + b

halve : i32 -> Option i32
halve n
  | n % 2 == 0 = Some $ n / 2
  | _          = None

main : ()
main =
  println! \-> "{(add 1 2)}"
  println! \-> "{(.is_some (halve 4))}"
  ()
```

`assert!` on an `==` becomes `assert_eq!`, which prints both values when they differ.

```voltaic
test "adds two numbers"
  assert! \-> add 1 2 == 3

test "rejects an odd input"
  assert! \-> (halve 3).is_none ()
```

Two descriptions that differ only in punctuation make the same slug, so the second takes an
index.

```voltaic
test "halves, evenly"
  assert! \-> halve 4 == Some 2

test "halves evenly"
  assert! \-> halve 8 == Some 4
```
