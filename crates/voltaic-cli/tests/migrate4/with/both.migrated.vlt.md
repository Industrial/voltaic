# Both meanings of `with`

Handlers, nested and built from a record, and two callback binds: one whose rest is a
single line, and one whose rest is two.

```voltaic
class Log
  log : &Self -> String -> ()

data Console = Console

data Prefixed
  prefix String

log (c Console) message = println! \-> "{message}"

log (p Prefixed) message = println! \-> "{p.prefix}{message}"

greet : String -> ()
greet name = log $ format! \-> "hello {name}"

shout : String -> ()
shout name =
  do Prefixed {
    prefix = "!! ".to_string (),
  }
    greet name
    ()

scale : Option i32 -> Option i32
scale o =
  o.map $ \v ->
    v * 2

shifted : Option i32 -> Option i32
shifted o =
  o.map $ \v ->
    w = v + 1
    w * 3

main : ()
main =
  do Console
    greet $ "ada".to_string ()
    shout $ "grace".to_string ()
  println! \-> "{(scale (Some 2)):?} {(shifted (Some 2)):?}"
  ()
```
