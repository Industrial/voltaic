# The marker in the dotted path spelling

The marker written with Voltaic 4's dotted attribute path, `@!voltaic.edition`, is the same
marker as `@!voltaic::edition`
([doc 141 §1.1](<../../../../docs/141 - Names, Records and Declarations.md>)). This file is in
the test edition and binds no reserved word, so it builds.

```voltaic
@!voltaic.edition "test"

main : ()
main =
  println! \-> "dotted"
  ()
```
