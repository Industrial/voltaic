# class_block_foreign

#523 (doc 141 §4.1): an instance of a foreign class is a block under its type, headed by
the class with no keyword. The file has no class head to lend the members their
signatures, so they carry them; a member whose signature takes `&Self` reads the fields
by name and the receiver as `it`. A bare class name works too when no `class` in the file
declares it, as the `Default` block below shows; a member with no receiver goes through
as written.

```voltaic
data Diagnostic
  code    u32
  message String

  std.fmt.Display
    fmt : &Self -> &mut std.fmt.Formatter '_ -> std.fmt.Result
    fmt f = write! \-> f \-> "{code}: {message}"

data Token u8

  Default
    default : Self
    default = Token 7

main =
  d = Diagnostic
    code: 404
    message: String::from "not found"
  print "{d}"
  t : Token = Default::default ()
  print "{t.0}"
```
