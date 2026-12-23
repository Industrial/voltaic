# Error types as `data`

A `data` whose variants each end in a string literal is an error type: the emitter writes
the enum, a `Display` impl that formats each variant's message, and an `Error` impl. `{0}`
and `{1}` in a message name the variant's fields.
[Doc 86 §4.4](<../docs/86 - Voltaic 2.md>) is the design.

```voltaic
data ConfigError
  -- | A key the configuration does not set. A variant's doc comment reaches
  -- | the enum as `///`, exactly as it does on a plain `data`.
  = Missing String "missing key: {0}"
  | Invalid String u32 "invalid value {0} at line {1}"
  | Closed "closed"
```

A variant with no payload still has its message.

```voltaic
shown : &ConfigError -> String
shown e = format! \-> "{e}"
```

The `Error` impl lets the type coerce to a `Box<dyn Error>`.

```voltaic
boxed : ConfigError -> Box (dyn std::error::Error)
boxed e = Box::new e
```

A derive list on an error type is merged with the `Debug` the `Error` impl needs, so
`.clone` and `==` work below.

```voltaic
@derive Debug Clone PartialEq
data FetchError
  = Timeout u32 "timed out after {0}s"
  | Refused "refused"

retried : &FetchError -> bool
retried e = e.clone () == Timeout 5
```

A variant converting from another error has no `data` form: those conversions come from
the effect row.

```voltaic
main : ()
main =
  println! \-> "{(shown (&Missing (String::from "root")))}"
  println! \-> "{(shown (&Invalid (String::from "x") 12))}"
  println! \-> "{(shown (&Closed))}"
  println! \-> "{(boxed (Closed))}"
  println! \-> "{(retried (&Timeout 5))} {(retried (&Refused))} {(Timeout 5)}"
  ()
```
