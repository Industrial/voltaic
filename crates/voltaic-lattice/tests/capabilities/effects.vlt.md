# Effects

A program for `capabilities.rs`, which solves it with Lattice and checks the case its name gives: effects. The test concerns how Lattice reads the effects a program's capabilities declare.

```voltaic
class Log
  log : &Self -> String -> ()

class Tally
  bump : &mut Self -> u32 -> ()

data Console = Console

instance Log Console
  log : &Self -> String -> ()
  log it message = println! \-> "{message}"

greet : String -> ()
greet name = log name

visit : String -> ()
visit name =
  greet $ name.clone ()
  bump 1
  ()

visits : Vec String -> ()
visits names =
  mut it = names.into_iter ()
  loop
    Some name = it.next () else break
    visit name
  ()

quiet : String -> ()
quiet name =
  with Console
    greet name
    ()

shadowed : String -> ()
shadowed name =
  log = \m -> println! \-> "{m}"
  log name
  ()
```
