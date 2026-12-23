# An effect used inside a member

A capability is threaded through top-level functions only, so an operation called inside a
member is unhandled there.

```voltaic
class Log
  log : &Self -> String -> ()

class Greet
  greet : &Self -> ()

data Console = Console

data Ada = Ada

log (c Console) message = println! \-> "{message}"

greet (a Ada) = log $ "ada".to_string ()

main : ()
main = ()
```
