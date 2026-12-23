# The `errors` declaration

`errors` declares an error type in one place: the emitter writes the enum, a `Display`
impl that formats each variant's message, an `Error` impl, and a `From` impl for each
`from` row, which is what lets a parse error convert where it is propagated. `{0}` and
`{1}` in a message name the variant's fields. The program prints each message, so a
`Display` arm bound to the wrong field prints the wrong value. `error_data.vlt.md` writes
the same shape as a `data`. [Doc 03 §12.5](<../docs/03 - Voltaic Surface Design.md>) is
the design.

The file opens with `@!voltaic::propagate`, so a call to a fallible function whose value
is used propagates its failure with no `?` written.

```voltaic
@!voltaic::propagate

errors ConfigError
  Missing String                         "missing key: {0}"
  Invalid String u32                     "invalid value {0} at line {1}"
  Closed                                 "closed"
  from std::num::ParseIntError as Parse  "not a number: {0}"
```

The variants are in scope under their own names, as a `data`'s constructors are, and the
qualified form `ConfigError::Invalid` still works. `raw.parse ()` propagates its
`ParseIntError`, which the generated `From` turns into `Parse`.

```voltaic
retries : &str -> Result u32 ConfigError
retries raw = Ok n
  where
    n = raw.parse ()

describe : &ConfigError -> String
describe e = e.to_string ()

main : ()
main =
  println! \-> "{(describe (&Missing (String::from "retries")))}"
  println! \-> "{(describe (&ConfigError::Invalid (String::from "x") 7))}"
  println! \-> "{(describe (&ConfigError::Closed))}"
  println! \-> "{(.is_ok (retries "12"))}"
  println! \-> "{(.is_err (retries "nope"))}"
  ()
```
