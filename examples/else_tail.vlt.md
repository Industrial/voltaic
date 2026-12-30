# A binding's `else` tail

A binding whose pattern can fail carries an `else` tail, which must diverge. It lowers to
Rust's let-else. [Doc 87 §5.6](<../docs/87 - Voltaic 2 Surface Design.md>) is the design.

`loop` is the iteration construct with early exit, and `break` is an expression of type
`!`, so it is a legal tail. A binding whose tail is a bare `break`, as a loop's first
statement, is Rust's `while let`, and the emitter writes it that way.

```voltaic
summed : Vec u64 -> u64
summed xs =
  rest  = xs
  total = 0
  loop
    Some v = (&mut rest).pop! else break
    total += v
  total
```

The tail takes any diverging statement. With no `return`, a function's early exit is a
`break` out of a labelled block around the body, carrying the function's value.

```voltaic
head_if_even : &[u64] -> Option u64
head_if_even xs = 'found
  Some head = xs.first! else break 'found None
  | *head % 2 == 0 = Some $ *head
  | _              = None
```

The tail can be an indented block. The formatter keeps a block only when it holds more than
one statement.

```voltaic
labelled : Option u64 -> &'static str
labelled held = 'out
  Some n = held else
    print "nothing to label"
    break 'out "none"
  | n > 10 = "big"
  | _      = "small"
```

The tail works on any refutable pattern, here `Ok n` on a `Result`. The ascription is
parenthesised, since a type would otherwise take the `else` into itself.

```voltaic
parsed : &str -> u64
parsed text = 'out
  Ok n = (text.parse! : Result u64 _) else break 'out 0
  n

main =
  print "{(summed ([1, 2, 3] : Vec u64))}"
  print "{(.unwrap_or 0 (head_if_even (&[1, 4, 5])))} {(.unwrap_or 0 (head_if_even (&[])))}"
  print "{(labelled (Some 20))} {(labelled (Some 2))} {(labelled None)}"
  print "{(parsed "41")} {(parsed "nope")}"
```
