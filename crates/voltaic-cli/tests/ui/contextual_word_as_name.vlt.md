# A contextual word read as its construct where a name was meant

`async` left the keyword list at #527, so `async = 4` binds a name. Before another name it
still opens the `async` construct, so `async x = 1` is VLT0114 naming the word, not the
generic error the statement rule would report about a line break before a body. (This case
was `unsafe x = 1` until #524 narrowed `unsafe` to the places a 3.x `unsafe` could begin.)

```voltaic
main : ()
main =
  async x = 1
  print "{x}"
```
