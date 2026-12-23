# A checked contract

`@checked` turns a clause the solver cannot prove into an `assert!`, and the function's
row gains `panic`. What is proved still emits nothing.

`share`'s first row is proved, so only the second result is checked, at exit: division is
outside the solver's fragment, so it cannot know that `total / parts` is at most `total`.
`nth`'s precondition is proved at the first call and not at the second, where `i` comes
from outside, so `nth` checks it once, at entry, instead of the second call being an
error.

```voltaic
@checked
share : u64 -> u64 -> u64 where result <= total
share total parts =
  | parts == 0 = 0
  | _          = total / parts

@checked
nth : &[i64] -> usize -> i64
nth xs (i where i < xs.len) = xs[i]

pick : &[i64] -> usize -> i64
pick xs i = nth xs i

main : ()
main =
  ys = [10, 20, 30]
  println! \-> "{(share 9 0)} {(share 9 2)}"
  println! \-> "{(nth (&ys) 0)} {(pick (&ys) 2)}"
  ()
```
