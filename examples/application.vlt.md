# Application with `$` and pipelines

A function is applied by writing its arguments after it, and `f $ x` applies `f` to
everything on its right, which saves the parentheses around a last argument. The program
prints the results; a `$` grouped with the wrong operand still compiles but prints a
different value, so the `.stdout` is the check.
[Doc 18 §2.1](<../docs/18 - Haskell.md>) specifies application.

```voltaic
show : i32 -> String
show n = "{n}"

twice : String -> String
twice s = "{s}{s}"
```

A function of two arguments is applied by juxtaposition, `sum_of 2 3`.

```voltaic
sum_of : i32 -> i32 -> String
sum_of a b = "{a} + {b}"
```

`$` is right-associative and binds more loosely than everything else, so
`twice $ show 7` is `twice (show 7)`.

```voltaic
nested : String
nested = twice $ show 7
```

A method's receiver is its last argument, so in `(show 3).len ()` the receiver is
`show 3`.

```voltaic
chained : usize
chained = (show 3).len ()
```

`filter`, `map` and `count` chain over an iterator and lower to one Rust method chain. A
link with arguments ends a chain, so the call it continues is bracketed.

```voltaic
evens_doubled : Vec i32 -> usize
evens_doubled xs = ((xs.iter ().filter (\n -> *n % 2 == 0)).map (\n -> n * 2)).count ()

main : ()
main =
  println! \-> "{1 + 2}"
  println! \-> "{sum_of 2 3}"
  println! \-> "{(nested ())}"
  println! \-> "{(chained ())}"
  println! \-> "{(evens_doubled (.to_vec ([1, 2, 3, 4, 5, 6])))}"
  ()
```
