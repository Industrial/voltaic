# A binding's `else` tail

A binding whose pattern can fail carries an `else` tail, which must diverge. It lowers to
Rust's let-else. [Doc 87 §5.6](<../docs/87 - Voltaic 2 Surface Design.md>) is the design.

`loop` is the iteration construct with early exit, and `break` is an expression of type
`!`, so it is a legal tail. A binding whose tail is a bare `break`, as a loop's first
statement, is Rust's `while let`, and the emitter writes it that way.

```voltaic
summed : Vec u64 -> u64
summed xs =
  mut rest  = xs
  mut total = 0
  loop
    Some v = (&mut rest).pop () else break
    total += v
  total
```

The tail takes any diverging statement; `return` binds or leaves the function.

```voltaic
head_if_even : &[u64] -> Option u64
head_if_even xs =
  Some head = xs.first () else return None
  | *head % 2 == 0 =
    return Some $ *head
  None
```

The tail can be an indented block. The formatter keeps a block only when it holds more than
one statement.

```voltaic
labelled : Option u64 -> &'static str
labelled held =
  Some n = held else
    println! \-> "nothing to label"
    return "none"
  | n > 10 =
    return "big"
  "small"
```

The tail works on any refutable pattern, here `Ok n` on a `Result`. The ascription is
parenthesised, since a type would otherwise take the `else` into itself.

```voltaic
parsed : &str -> u64
parsed text =
  Ok n = (text.parse () : Result u64 _) else return 0
  n

main : ()
main =
  println! \-> "{(summed ([1, 2, 3] : Vec u64))}"
  println! \-> "{(.unwrap_or 0 (head_if_even (&[1, 4, 5])))} {(.unwrap_or 0 (head_if_even (&[])))}"
  println! \-> "{(labelled (Some 20))} {(labelled (Some 2))} {(labelled None)}"
  println! \-> "{(parsed "41")} {(parsed "nope")}"
  ()
```
