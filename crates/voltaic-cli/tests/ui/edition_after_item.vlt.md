# An edition marker after the first item

An edition governs the whole file, so its marker stands before the first item, like every
other inner attribute. Here it follows `main`, which is `VLT0152`
([doc 143 §3.2](<../../../../docs/143 - The Workspace and the Freeze.md>)).

```voltaic
main : ()
main =
  ()

@!voltaic::edition "4.0"

other : ()
other =
  ()
```
