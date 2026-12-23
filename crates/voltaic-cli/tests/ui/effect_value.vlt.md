# A function needing an effect, passed as a value

A capability is passed at a call, so a function that needs one cannot be passed as a
value.

```voltaic
class Log
  log : &Self -> String -> ()

data Console = Console

log (c Console) message = println! \-> "{message}"

greet : String -> ()
greet name = log name

each : Vec String -> ()
each names =
  names.into_iter ().for_each greet
  ()

main : ()
main =
  with Console
    each $ vec! \-> "ada".to_string ()
    ()
```
