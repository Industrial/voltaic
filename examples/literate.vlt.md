# A literate program

This file is Markdown. Voltaic compiles the fenced `voltaic` blocks, in order, as
one module, and keeps the prose: before the first block it becomes the module's
documentation, between blocks it documents the item that follows.

```voltaic
import std::fmt::Write as _
```

## Triangular numbers

The `n`th triangular number is the sum of the first `n` whole numbers. Gauss's
closed form avoids the loop:

```
triangle n = n * (n + 1) / 2
```

That fence has no language, so it stays an illustration and never becomes a
doctest.

```voltaic
triangle : u64 -> u64
triangle n = n * (n + 1) / 2
```

A block marked `ignore` is shown but not compiled:

```voltaic ignore
triangle n = sum [1 .. n]
```

## A table of them

Builds one line per number, so the output is easy to check by eye.

~~~vlt
table : u64 -> String
table count =
  mut out = String::new ()
  mut n   = 1
  loop
    | n > count =
      break
    t        = triangle n
    _written = writeln! \-> out \-> "{n}: {t}"
    n += 1
  out
~~~

The entry point prints the first five.

```voltaic
main : ()
main =
  print! \-> "{(table 5)}"
  ()
```

Prose after the last block has no item to document, so it stays a plain comment.
