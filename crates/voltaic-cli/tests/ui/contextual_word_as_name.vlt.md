# A contextual word read as its construct where a name was meant

`unsafe` left the keyword list at #524, so `unsafe = 4` binds a name. Before another name it
still opens the 3.x `unsafe` construct, so `unsafe x = 1` is VLT0114 naming the word, not the
generic error the statement rule would report about a line break before a body.

```voltaic
main : ()
main =
  unsafe x = 1
  print "{x}"
```
