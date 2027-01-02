# A `given` inside a string is not a signature

The shape of `crates/voltaic-driver/vlt/migrate4/given_retired.vlt.md` itself (#505): a
line that searches for ` : given <` holds the words in a string literal, and the list they
seem to open never closes on that line. What stands before them is not a name, so the line
is not a signature and the rewrite leaves it, and the signature above it takes the clause
as any other.

```voltaic
labelled : given <T: Into<String>> T -> String
labelled t = t.into!

opens : &str -> bool
opens line = line.contains " : given <"

main =
  print "{(labelled "a")} {(opens "f : given <T")}"
```
