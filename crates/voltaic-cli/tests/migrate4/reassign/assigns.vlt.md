# Every `:=` whose target keeps its meaning under `=`

`sum` assigns an outer name from a loop body, `tally` a field of the receiver, `poke` a
field, an index and a dereference, and `drain` discards with `_ :=`. Each becomes `=`; a
compound assignment, `+=`, is left as it is. The Rust is the same program, and only `_`
reads differently, `let _ = …`, which is the one difference the gate accepts.

```voltaic
data Counter
  count u64

  tally : &mut Self -> u64 -> ()
  tally k =
    count := count + k
    ()

sum : &[i64] -> i64
sum xs =
  mut total = 0
  mut i     = 0
  loop
    | i >= xs.len () =
      break
    total := total + xs[i]
    i += 1
  total

poke : &mut Vec i64 -> ()
poke xs =
  mut n = 1
  r     = &mut n
  *r := 5
  xs[0] := n
  mut c = Counter {
    count = 0,
  }
  c.count := 2
  ()

drain : Vec i64 -> ()
drain xs =
  _ := xs.len ()
  ()

main : ()
main =
  mut xs = [1, 2].to_vec ()
  poke (&mut xs)
  drain (xs.clone ())
  println! \-> "{(sum (&xs))}"
```
