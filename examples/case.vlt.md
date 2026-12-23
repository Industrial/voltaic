# Pattern rows

A run of `| pattern = body` rows on one scrutinee is Rust's `match`. `or` between patterns
is Rust's `|`. The program prints a word per case, so an arm lowered to the wrong pattern
prints the wrong word. [Doc 87 §5.7](<../docs/87 - Voltaic 2 Surface Design.md>) is the
design.

```voltaic
label : u32 -> &'static str
label age =
  -- A comment and an attribute above an arm, and a comment after one, all
  -- reach the Rust: they are trivia, never discarded.
  | age is n && n > 65    = "senior"
  @allow unreachable_patterns
  | age is 18..=64        = "adult"  -- the working years
  | age is 13 or 14 or 15 = "young"
  | age is 0..13          = "child"
  | _                     = "teen"
```

A `match` is an expression, so its rows can be a binding's value.

```voltaic
describe : char -> &'static str
describe c =
  kind =
    | c is 'a' or 'e' or 'i' or 'o' or 'u' = "vowel"
    | _                                    = "consonant"
  kind
```

An arm body is an expression, and an indented block is one, so an arm with statements in
it needs no marker.

```voltaic
grade : u32 -> &'static str
grade score =
  | score is 0      =
    -- A comment inside an arm body, which a
    -- collapsed arm would have nowhere to put.
    base = "none"
    base
  | score is 1..=59 = "fail"
  | _               = "pass"
```

A compound assignment is an expression too, so it is an arm body. Every arm here is `()`,
as rustc requires.

```voltaic
evens : u32 -> u32
evens limit =
  mut count = 0
  mut it = (1..limit).into_iter ()
  loop
    Some n = it.next () else break
    | n % 2 is 0 =
      count += 1
    | _          = ()
  count

main : ()
main =
  println! \-> "{(label 80)}"
  println! \-> "{(label 30)}"
  println! \-> "{(label 14)}"
  println! \-> "{(label 5)}"
  println! \-> "{(label 17)}"
  println! \-> "{(describe 'e')}"
  println! \-> "{(describe 'z')}"
  println! \-> "{(grade 0)}"
  println! \-> "{(grade 10)}"
  println! \-> "{(grade 90)}"
  println! \-> "{(evens 10)}"
  ()
```
