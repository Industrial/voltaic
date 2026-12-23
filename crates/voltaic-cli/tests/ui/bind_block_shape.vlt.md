# `do .` with no method

`do .` with no method name after the dot is `VLT0103`, the "expected a name" code the
signature line and the equation use. `do` with no `.` is `VLT0114` (`reserved_do.vlt.md`),
and `do .method` with no indented body is `VLT0105`, so the named bind reuses its
neighbours' diagnostics and puts what is specific to it in the help line. [Doc
80](<../../../../docs/80 - 86 - The Named Bind.md>) is the design.

```voltaic
main : ()
main =
  x = do .
  ()
```
