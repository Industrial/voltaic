# The retired `=` pattern test

The retired `=` pattern test, and the diagnostic that is the migration guide.

Every program written before that row spells a pattern test `P = e`, so the error message
has to say what to write instead.

Detected with the same scanner the `is` form uses, given the other marker, so the message
cannot describe a shape the detection does not find. The depth rule is what keeps a record
literal's `=` out of it.

```voltaic
check : Option i32 -> i32
check o =
  | Some v = o =
    return v
  0
```
