# Arrays and array repeat

A bracketed literal is an array. `[1, 2, 3]` lists its elements and `[0u8; 4]` repeats one
value a fixed number of times; the `;` tells the two apart. Both lower to the same Rust
array expression, so a repeat stays on the stack, and an ascription `: Vec T` is what
makes a growable vector of either. `zeros` returns a `[u8; 4]`, a type a `Vec` does not
have, so the repeat must lower to an array for this to compile.
[Doc 27](<../docs/27 - 29 - Array Repeat, and Two Retired Tokens.md>) is the design.

```voltaic
zeros : [u8; 4]
zeros = [0u8; 4]
```

The count can be a `const` as well as a literal.

```voltaic
const WIDTH : usize = 3

row : [i32; 3]
row = [7; WIDTH]
```

The list form beside it, ascribed to `Vec i32`.

```voltaic
growable : Vec i32
growable = [1, 2, 3] : Vec i32
```

Repeats and lists nest, in either order, with no special case.

```voltaic
grid : [[u8; 2]; 2]
grid = [[1u8; 2]; 2]

lists : Vec [u8; 2]
lists = [[0u8; 2], [1u8; 2]] : Vec [u8; 2]
```

A growable repeat is `vec![0; n]`, an ordinary macro call, or a repeat ascribed to
`Vec T`.

```voltaic
total : usize
total = (zeros ()).len () + (row ()).len () + (growable ()).len ()
```

`(..)` is the full range, passed like any other argument. A link with arguments ends a
method chain, so the call it continues is bracketed.

```voltaic
drained : Vec u32 -> Vec u32
drained v =
  mut w = v
  (w.drain (..)).collect ()

main : ()
main =
  println! \-> "{(.len (zeros ()))}"
  -- Bound rather than interpolated so the `) [ «int» ]` run stays visible to
  -- `construct_coverage` — see the note in `examples/expressions.vlt.md`.
  first = (row ())[0]
  println! \-> "{first}"
  println! \-> "{(.len (growable ()))}"
  println! \-> "{(grid ())[1][0]}"
  println! \-> "{(.len (lists ()))}"
  println! \-> "{(total ())}"
  kept = drained $ (1..4).collect ()
  println! \-> "{(.len kept)}"
  ()
```
