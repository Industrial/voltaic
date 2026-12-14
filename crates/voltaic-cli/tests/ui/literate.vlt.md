# A unit body must end in `()`

Voltaic rejects this before rustc sees it, and the diagnostic names this file
and the Markdown line, not a line of the extracted code.

```voltaic
main : ()
main =
  println! "hi"
```
