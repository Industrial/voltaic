# An inconsistent dedent inside brackets

Inside brackets a line may sit at any indentation deeper than the statement, but a dedent
must still match a level already open. Six spaces matches none: `VLT0002`.

```voltaic
main : ()
main =
  xs = [ 1
       , 2
      , 3
       ]
  println! \-> "{xs}"
  ()
```
