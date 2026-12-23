# An unhandled effect

`main` takes no parameters, so it cannot be handed a capability, and a call that needs
`Log` must run under a handler.

```voltaic
class Log
  log : &Self -> String -> ()

data Console = Console

log (c Console) message = println! \-> "{message}"

greet : String -> ()
greet name = log name

main : ()
main =
  greet $ "ada".to_string ()
  ()
```
