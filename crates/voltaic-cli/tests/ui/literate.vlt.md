# A refused page names the Markdown line

Voltaic rejects this before rustc sees it, and the diagnostic names this file
and the Markdown line, not a line of the extracted code.

```voltaic
main =
  bigger = max v1: 2 3
  println! "{bigger}"
```
