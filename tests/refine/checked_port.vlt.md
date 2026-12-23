# A refined type with a runtime check

A refined type carries the runtime check its author names. The predicate is written once,
on `Port`. `Port::parse` is the one place a value is checked at run time, and the solver
proves that it builds a `Port` only where the predicate holds. Past the check, on the
`Some` branch, the predicate is a hypothesis, so `listen` and `registered` are proved
without a second check. "0" and "50000" are rejected at decode: they are the values the
proof assumes cannot exist inside. Passing the value to a call forgets what is known about
it, as for any name with no written type ([doc 95 §10.11](<../../docs/95 - 97 - Refinements.md>)), so each branch makes one refined
call.

```voltaic
@voltaic::refine check = Port::parse
@derive Debug Clone Copy
data Port u16 where it.0 >= 1 && it.0 <= 49151

Port::parse : &str -> Option Port
Port::parse text =
  Ok n = text.parse () else return None
  | n >= 1 && n <= 49151 = Some $ Port n
  | _                    = None

listen : Port -> u16
listen (port where port.0 >= 1) = port.0

registered : Port -> bool
registered (port where port.0 <= 49151) = port.0 >= 1024

describe : &str -> String
describe text =
  | Port::parse text is Some port = format! \-> "{text}: listening on {(listen port)}"
  | _                             = format! \-> "{text}: rejected at the boundary"

main : ()
main =
  println! \-> "{(describe "8080")}"
  println! \-> "{(describe "80")}"
  println! \-> "{(describe "0")}"
  println! \-> "{(describe "50000")}"
  println! \-> "{(describe "70000")}"
  Some admin = Port::parse "8443" else return ()
  println! \-> "admin: registered {(registered admin)}"
  ()
```
