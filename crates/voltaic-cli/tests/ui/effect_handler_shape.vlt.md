# A handler with no instance

A handler supplies the effects its type has instances of, and `Silent` has an instance of
none.

```voltaic
class Log
  log : &Self -> String -> ()

data Console = Console

data Silent = Silent

log (c Console) message = println! \-> "{message}"

greet : String -> ()
greet name = log name

main : ()
main =
  with Silent
    greet $ "ada".to_string ()
    ()
```
