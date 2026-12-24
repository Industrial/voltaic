# macro_import_function

#510, run. `write` is a standard macro, but a Voltaic binding wins: once
`import std::fs::write` names it, `write path data` calls the function, rule 1 of
[doc 139 §7.1](<../../../../docs/139 - Voltaic 4 Tokens.md#71-the-40-spelling-and-the-recognition-rule>).

```voltaic
import std::fs::write

main : ()
main =
  path    = (std::env::temp_dir ()).join "voltaic_macro_import_function.txt"
  written = write (&path) "data"
  print "{written.is_ok ()}"
  ()
```
