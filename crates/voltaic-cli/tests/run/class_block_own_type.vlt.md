# class_block_own_type

#523, by the owner's ruling of 2027-01-01
([doc 141 §4.6](<../../../../docs/141 - Names, Records and Declarations.md#46-diagnostics>)):
a top-level class block may stand anywhere in the file that declares its type, as #530 let
it stand in any file. Each block below is `instance` with the word deleted, for `Failure`,
declared above: a foreign class's, one with no members, which is its header alone, and one
of a class declared below the type and the block, whose members read their receiver as
they did under `instance`. Until the ruling each was `VLT0148`.

```voltaic
import std.error.Error

@derive Debug
data Failure
  reason String

std.fmt.Display Failure
  fmt : &Self -> &mut std.fmt.Formatter '_ -> std.fmt.Result
  fmt it f = write f "failed: {}" it.reason

Error Failure

Describe Failure
  describe it = format "a failure, {}" it.reason

class Describe
  describe : &Self -> String

main =
  failure = Failure reason: (String.from "disk full")
  print "{(failure.describe!)}"
  boxed : Box (dyn Error) = Box.new failure
  print "{boxed}"
```
