# handler_do

#526, run. `do h` and a block indented under it runs the block under the handler `h`,
which is Voltaic 4's spelling of the effect handler's `with h`
([doc 141 §7.3](<../../../../docs/141 - Names, Records and Declarations.md#73-with-culled-q19>)).
The handler here is a constructor, a record built on the `do` line, and a local lent in
place, and the scopes nest: the inner `Prefixed` handles `Log` inside `shout`, the outer
`Console` everywhere else, and `counter` is still the caller's after its scope.

```voltaic
class Log
  log : &Self -> String -> ()

class Tally
  bump : &mut Self -> u32 -> ()

data Console = Console

data Prefixed
  prefix String

data Counter
  total u32

log (c Console) message = print "{message}"

log (p Prefixed) message = print "{p.prefix}{message}"

bump (c Counter) n =
  c.total += n
  ()

greet : String -> ()
greet name = log $ format "hello {name}"

visit : String -> ()
visit name =
  greet name.clone!
  bump 1
  ()

shout : String -> ()
shout name =
  do Prefixed prefix: "!! ".to_string!
    greet name
    ()

main : ()
main =
  mut counter = Counter total: 0
  do Console
    do counter
      visit "ada".to_string!
      visit "alan".to_string!
      shout "grace".to_string!
  print "{counter.total} visits"
  ()
```
