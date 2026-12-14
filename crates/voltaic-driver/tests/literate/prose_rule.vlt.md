# Before the first block

Prose here is the module's documentation.

It keeps its blank lines inside the run.

```voltaic
import std::fmt
```

This prose precedes a block that opens with an `import`, which takes no doc
comment, so it stays a plain comment.

```voltaic
import std::io
```

This documents `area`. The blank line between this run and the block is not a
documentation line.



```voltaic

area : u32 -> u32
area side = side * side
```

A test takes no doc comment either.

```voltaic
test "a square of two has area four"
  assert_eq! \-> area 2 \-> 4
```

| A table row | after the last block |
|---|---|
| stays | a plain comment |

!important stays plain too.
