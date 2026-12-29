# No-argument calls the parser folded into a loop

A cursor, `mut it = e`, and a `loop` whose first line steps it are one `for` in the syntax
tree, which holds neither the cursor's `.next ()` nor an `.into_iter ()` written after its
source. `migrate4/bang_call` respells both from the folded loop, including the `.next ()` of a
cursor over a bracketed source and of one whose name another name ends in.

```voltaic
total : Vec u64 -> u64
total xs =
  sum = 0
  mut it = xs.into_iter ()
  loop
    Some x = it.next () else break
    sum += x
  sum

lengths : &[String] -> usize
lengths words =
  best = 0
  mut sit = (words.iter ().map (w -> w.len ())).into_iter ()
  loop
    Some n = sit.next () else break
    best += n
  best

main : ()
main =
  names = vec! \-> "ab".to_string () \-> "abc".to_string ()
  println! \-> "{total (vec! \-> 1 \-> 2)} {lengths (&names)}"
  ()
```
