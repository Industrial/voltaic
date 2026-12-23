# User-declared effects

An effect is a `class` whose members take `&Self` or `&mut Self`: those members are its
operations, and code calls them by their bare names, with no receiver. A handler is any
value of a type with an instance of the class, and `with h` runs the code indented below
it under that handler.
[Doc 114](<../docs/114 - 116 - User-Declared Effects.md>) is the design.

Lattice infers which effects each function needs (`voltaic sig` prints `needs Log, Tally`
beside the row), and the driver threads each one as a generic parameter, `&impl Log`, or
`&mut impl Tally` when an operation takes `&mut Self`. Nothing is boxed and nothing is
dispatched dynamically: `benchmarks/pairs/effect_handler` and `effect_state` compile to
the same optimised code as passing the capability by hand.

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

log (c Console) message = println! \-> "{message}"

log (p Prefixed) message = println! \-> "{p.prefix}{message}"

bump (c Counter) n =
  c.total += n
  ()
```

`greet` needs `Log` only.

```voltaic
greet : String -> ()
greet name = log $ format! \-> "hello {name}"
```

`visit` needs `Log` through `greet`, and `Tally` directly.

```voltaic
visit : String -> ()
visit name =
  greet $ name.clone ()
  bump 1
  log $ format! \-> "bye {name}"
  ()
```

The needs reach through a loop as well.

```voltaic
visits : &[String] -> ()
visits names =
  mut it = names.iter ()
  loop
    Some name = it.next () else break
    visit $ name.clone ()
  ()
```

A function that handles `Log` itself needs nothing: an inner handler wins over any outer
one.

```voltaic
shout : String -> ()
shout name =
  with Prefixed {
    prefix = "!! ".to_string (),
  }
    greet name
    ()

main : ()
main =
  mut counter = Counter {
    total = 0,
  }
  names = ["ada".to_string (), "alan".to_string ()]
  -- A constructor is the handler's value; a local is lent in place, so
  -- `counter` is still ours after the scope.
  with Console
    with counter
      visits $ &names
      shout $ "grace".to_string ()
  println! \-> "{counter.total} visits"
  ()
```
