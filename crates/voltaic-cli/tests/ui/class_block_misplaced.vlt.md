# A class block at top level for a type this file declares

An instance is a class block, and when the file declares the type it sits **under** the
type, indented below its `data`
([doc 141 §4.6](<../../../../docs/141 - Names, Records and Declarations.md#46-diagnostics>)).
A top-level block whose header names `Square`, declared above, has a second home, so it is
`VLT0148`. A top-level block for a type declared elsewhere is that type's instance, `instance` with the word deleted (#530).

```voltaic
data Square
  side f64

std.fmt.Display Square
  fmt : &Self -> &mut std.fmt.Formatter '_ -> std.fmt.Result
  fmt f = write! \-> f \-> "{side}"

main =
  print "{Square { side = 2.0 }}"
```
