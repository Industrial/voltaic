# else_fallback_is_lazy

`else` evaluates its fallback only when the value is missing (#670, doc 03 §12.1). `bump` counts its calls in a `Cell`, which Lattice reads as no effect, so each count below is the number of fallbacks that ran: none for a present `Option` or an `Ok`, one for `None` or an `Err`. A literal, a path or a plain name costs nothing to evaluate, so those stay `unwrap_or`.

```voltaic
import std::cell::Cell

const SPARE : u32 = 5

bump : &Cell u32 -> u32
bump calls =
  calls.set $ calls.get () + 1
  100 + calls.get ()

held : u32 -> Option u32
held n =
  | n > 0 = Some n
  | _     = None

read : &str -> Result u32 String
read text =
  | text == "7" = Ok 7
  | _           = Err $ "unreadable".to_string ()

shown : Option u32 -> &Cell u32 -> String
shown found calls = "{(found else bump calls)}"

main : ()
main =
  calls   = Cell::new 0
  present = held 3 else bump (&calls)
  println! \-> "{present} after {calls.get ()}"
  missing = held 0 else bump (&calls)
  println! \-> "{missing} after {calls.get ()}"
  parsed = read "7" else bump (&calls)
  println! \-> "{parsed} after {calls.get ()}"
  failed = read "x" else bump (&calls)
  println! \-> "{failed} after {calls.get ()}"
  named = read "7" else e -> e.len () as u32 + bump (&calls)
  println! \-> "{named} after {calls.get ()}"
  unnamed = read "x" else e -> e.len () as u32 + bump (&calls)
  println! \-> "{unnamed} after {calls.get ()}"
  println! \-> "{(held 4 else bump (&calls))} {(read "7" else bump (&calls))} after {calls.get ()}"
  println! \-> "{shown (Some 6) (&calls)} after {calls.get ()}"
  println! \-> "{shown None (&calls)} after {calls.get ()}"
  spare = 8
  println! \-> "{(held 0 else 1)} {(held 0 else SPARE)} {(held 0 else spare)} {(read "x" else 2)} after {calls.get ()}"
  ()
```
