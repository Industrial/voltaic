# The contextual word `given` where a constraint clause would start

`given` left the keyword list at #527, so a binding named `given` is an ordinary name. Directly
before another name it still reads as the constraint clause it opens, so a parameter called
`given` ahead of a second parameter is VLT0114 naming the word, not a generic parse error about
a parameter name.

```voltaic
pick given x = given + x

main : ()
main =
  given = 2
  print "{given}"
```
