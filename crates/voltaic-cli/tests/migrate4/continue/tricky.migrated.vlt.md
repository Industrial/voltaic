# The `continue` shapes that went wrong at the driver's crossing

Each function here is a site the rewrite once turned into Rust that did not compile, or
into a program that did something else (#710), and the last two are sites it must leave
alone and report as manual.

`inserted` ends its loop body with a call whose value is not `()`. Put under a pattern
row, that call became the value of a `match` arm, beside arms whose value is `()`.

```voltaic
import std::collections::BTreeMap

inserted : Vec (Option u32) -> usize
inserted items =
  mut map = BTreeMap::new ()
  mut it = items.into_iter ()
  loop
    Some item = it.next () else break
    | item == Some 7 =
      map.insert 7 0
      ()
    | item is Some n =
      | n.checked_mul 3 is Some 0 =
        map.insert n 1
        ()
      | _                         =
        map.insert n (n * 2)
        ()
  map.len ()
```

`gathered` holds three ladders separated by blank lines. A blank line ends a ladder, so
they are three statements, and the rewrite once copied the second into the `| _ =` row of
the first while leaving it in place.

```voltaic
gathered : Vec u32 -> u32
gathered items =
  mut total = 0
  mut it = items.into_iter ()
  loop
    Some n = it.next () else break
    | n == 1     = ()
    | n % 2 == 0 =
      total += 10
      ()
    | n > 2      = total += n
  total
```

`joined` has a guard on the line after a ladder's last row. Rewritten, the guard's row
joined that ladder and was skipped whenever an earlier row ran.

```voltaic
joined : Vec u32 -> u32
joined items =
  mut total = 0
  mut it = items.into_iter ()
  loop
    Some n = it.next () else break
    | n > 4 = total += 100

    | n.checked_div 2 is Some half =
      total += half
  total
```

`chained` has two guards in a row and `skipped` two rows that only skip. Rewritten one at
a time, they became two nested `if let`s and two `if` rows with the same body, which clippy
refuses (#706); each pair is one row now.

```voltaic
chained : Vec (Option u32) -> u32
chained items =
  mut total = 0
  mut it = items.into_iter ()
  loop
    Some item = it.next () else break
    | item is Some n and n.checked_mul 2 is Some doubled =
      total += doubled
  total

skipped : Vec u32 -> u32
skipped items =
  mut total = 0
  mut it = items.into_iter ()
  loop
    Some n = it.next () else break
    | n == 1 or n == 4 = ()
    | _                =
      total += n
  total
```

`left` holds a `continue` at the end of its loop body, after a row that falls through:
nothing in the iteration follows it, so it is written `()`. `ranked` holds one inside a
value ladder, which has no mechanical answer, so it stays and is reported as manual with
its line.

```voltaic
left : Vec u32 -> u32
left items =
  mut total = 0
  mut it = items.into_iter ()
  loop
    Some n = it.next () else break
    | n == 3 = total += 1
    total += n
    ()
  total

ranked : Vec u32 -> u32
ranked items =
  mut total = 0
  mut it = items.into_iter ()
  loop
    Some n = it.next () else break
    step =
      | n > 5 = 2
      | _     = continue
    total += step
  total

main : ()
main =
  options = [Some 7, None, Some 0, Some 2, Some 3].to_vec ()
  numbers = [1, 2, 3, 4, 5, 6].to_vec ()
  a       = inserted $ options.clone ()
  b       = gathered $ numbers.clone ()
  c       = joined $ numbers.clone ()
  d       = left $ numbers.clone ()
  e       = ranked $ numbers.clone ()
  f       = chained $ options.clone ()
  g       = skipped numbers
  println! \-> "{a} {b} {c} {d} {e} {f} {g}"
  ()
```
