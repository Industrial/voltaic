# named_lifetime

Plan 96 leaf 4 and doc 86 §6.3: the emitter writes elided lifetimes, and
names one only where Rust's elision rules fail. None of the three
functions below writes a signature, and each infers a borrowed return.

`longer` returns either of two borrowed inputs, so elision has two
candidates and fails. Both reach the return, so both carry `'__vlt_a`.
`keep` also has two borrowed inputs, but only `text` reaches the return;
`noise` is only read and keeps its elided lifetime. `answer` has no
borrowed input at all, so the return is named alone.

Lattice does not infer lifetimes (plan 96 §1.3). It names one lifetime on
the return and on every input the escape walk says reaches it, and rustc's
borrow checker decides whether that is right (owner decision 2 on #29).

```voltaic
width : &str -> usize
width s = s.len ()

strip : &str -> &str
strip s = s.trim ()

longer a b =
  | width a >= width b = a
  | _                  = b

keep text noise =
  | width noise > 3 = text
  | _               = strip text

answer n =
  | n > width "abc" = "yes"
  | _               = "no"

main : ()
main =
  println! \-> "{longer "voltaic" "rust"}"
  println! \-> "{keep "  padded  " "ab"}"
  println! \-> "{keep "  padded  " "abcd"}"
  println! \-> "{answer 5}"
  ()
```
