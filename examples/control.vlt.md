# Control flow

Control flow is the ladder of `|` rows, `loop`, `break` and labelled blocks, and assignment.
The emitter folds a `loop` whose first statement leaves back into Rust's `while`,
`while let` or `for`. The program prints a value from each function, so a loop exit
negated wrongly prints a different number.
[Doc 23](<../docs/23 - 20 - Control Flow.md>) and
[doc 97](<../docs/97 - 99 - The Surface Contraction.md>) are the design, and
[doc 48](<../docs/48 - 54 - Assignment.md>) the design of assignment.

`classify` is a ladder used as a statement: each row's condition is tested in order, and
`_` is the last resort.

```voltaic
classify : i32 -> ()
classify n =
  | n > 0 = print "positive"
  | n < 0 = print "negative"
  | _     = print "zero"
```

The same ladder as a function's whole body, where it carries a value. Narrow branches
lower to one line of Rust, as rustfmt writes them.

```voltaic
tier : i32 -> &'static str
tier n =
  | n > 9 = "big"
  | _     = "small"
```

A ladder bound to a name is a value anywhere a binding can stand.

```voltaic
labelled : i32 -> &'static str
labelled n =
  out =
    | n > 9 = "big"
    | n > 4 = "middling"
    | _     = "small"
  out
```

An interpolation is inside one string token, so a ladder reaches it as a call.

```voltaic
bracketed : i32 -> String
bracketed n = "{tier n}"
```

A ladder reaches an argument by name too: `bracketed_block` binds it and passes the name
to `show`.

```voltaic
show : &str -> ()
show s = print "{s}"

bracketed_block : i32 -> ()
bracketed_block n =
  shown =
    | n > 9 = "big"
    | _     = "small"
  show shown
```

`settle` loops until `n` is over 5 and even. The exit is written as the condition to
leave on, with nothing to negate.

```voltaic
settle : i32
settle =
  n = 0
  loop
    | n > 5 and n % 2 == 0 =
      break
    n += 1
  n
```

A `loop` whose first statement leaves on a negated condition is Rust's `while`: the
emitter folds `| !(n > 0)` and `break` into `while n > 0`. `p = e else break` folds into
`while let` the same way.

```voltaic
countdown : i32 -> i32
countdown start =
  n     = start
  steps = 0
  loop
    | not (n > 0) =
      break
    n -= 2
    steps += 1
  steps
```

Rust's `for x in xs` is a `loop` over a cursor: a `mut` binding of the source's iterator,
then a `loop` whose first statement takes the next item or leaves. The parser folds the
shape back into `for`. A range needs no special case; it is parenthesised where `.` would
otherwise bind tighter.

```voltaic
count_up : ()
count_up =
  it = (1..4).into_iter!
  loop
    Some c = it.next! else break
    print "{c}"
```

A label before `loop` lets a `break` in a nested loop leave the outer one.

```voltaic
nested : i32
nested =
  seen = 0
  'outer loop
    it = (1..9).into_iter!
    loop
      Some d = it.next! else break
      seen += 1
      | d > 2 =
        break 'outer
  seen
```

An indented block is an expression, and `'name` labels one, so a value can leave a loop
that is not the last expression of a function. The labelled block is bound to a name.

```voltaic
first_square_over : i32 -> i32
first_square_over limit =
  found = 'search
    it = (1..20).into_iter!
    loop
      Some c = it.next! else break
      | c * c > limit =
        break 'search c
    0
  found
```

There is no `return`: a value leaves a loop through the labelled block around it, which
can be the function's whole body.

```voltaic
first_divisor : i32 -> i32
first_divisor n = 'found
  it = (2..20).into_iter!
  loop
    Some d = it.next! else break
    | n % d == 0 =
      break 'found d
  n
```

There is no `continue` either: a row that does nothing skips the rest of an iteration.

```voltaic
odd_sum : i32
odd_sum =
  total = 0
  it = (1..10).into_iter!
  loop
    Some c = it.next! else break
    | c % 2 == 0 = ()
    | _          =
      total += c
  total
```

`=` at the depth a name was bound binds a new one; inside a block below it, it assigns
to the existing place. The target is a general expression, so a swap is Rust's
destructuring assignment; what counts as a place is rustc's judgement.

```voltaic
swapped : bool -> String
swapped flip =
  a = 1
  b = 2
  | flip =
    (a, b) = (b, a)
  "{a}{b}"
```

A conditional update that replaces a value, which no compound operator does.

```voltaic
label : i32 -> &'static str
label n =
  out = "small"
  | n > 10 =
    out = "big"
  out
```

A field, an index and a dereference are each a place.

```voltaic
places : i32
places =
  mut v = [1, 2, 3].to_vec!
  v[0] = 9
  n = 0
  r = &mut n
  *r = 4
  v[0] + n
```

The five compound arithmetic operators. Each step depends on the one before, so an
operator lowered as the wrong one changes the result: 20, then +5, -3, ×4, ÷2 and mod 7,
gives 2.

```voltaic
compounded : i32
compounded =
  n = 20
  n += 5
  n -= 3
  n *= 4
  n /= 2
  n %= 7
  n
```

The five compound bitwise operators: 12, then xor 5, and 13, or 2, shift left 2 and
right 1, gives 22. `|=` does not clash with a ladder's bar, because a row's `|` is followed
by a condition, never by `=`.

```voltaic
masked : i32
masked =
  n = 12
  n ^= 5
  n &= 13
  n |= 2
  n <<= 2
  n >>= 1
  n
```

A nested block keeps its own names: `n_inner` is bound inside it, so the outer `n` is
still `1` after it. In 3.x the inner name could be `n` again, a shadow; from #511 an inner
`n = 2` assigns the outer `n`, so `voltaic migrate` renamed it (doc 140 §5.3).

```voltaic
shadowed : i32
shadowed =
  n = 1
  inner =
    n_inner = 2
    n_inner * 10
  n + inner
```

`.then` on an `Ordering` breaks a tie. `sort_by` is stable, so without the tiebreak the
output would be `31` instead of `13`. A method call is a receiver, so `.then` applies to
the whole of `b.1.cmp (&a.1)`.

```voltaic
ordered : String
ordered =
  rows = [(3, 2), (1, 2), (2, 9)] : Vec (i32, i32)
  rows.sort_by (a b -> (b.1.cmp (&a.1)).then (a.0.cmp (&b.0)))
  "{rows[1].0}{rows[2].0}"

main =
  classify 3
  classify $ 0 - 3
  classify 0
  print "{(tier 4)}"
  print "{(tier 40)}"
  print "{(labelled 20)}"
  print "{(labelled 7)}"
  print "{(labelled 1)}"
  print "{(bracketed 20)}"
  bracketed_block 20
  bracketed_block 1
  print "{(settle!)}"
  print "{(countdown 7)}"
  count_up!
  print "{(nested!)}"
  print "{(first_square_over 30)}"
  print "{(first_divisor 91)}"
  print "{(odd_sum!)}"
  print "{(swapped true)}"
  print "{(label 50)}"
  print "{(label 1)}"
  print "{(places!)}"
  print "{(compounded!)}"
  print "{(masked!)}"
  print "{(shadowed!)}"
  print "{(ordered!)}"
```
