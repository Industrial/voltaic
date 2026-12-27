# A receiver's name reused, beside a comment and a string that spell its new name

`whole` binds a local `it`, which `VLT0302` refuses, and `shadow_rename` renames it to
`each`. A comment and a string literal in the member already spell `each`, so the Rust
before holds the new name, but only where no use can be captured from: the gate looks for
it among the Rust's code alone, and accepts the rename.

```voltaic
data Bag
  items (Vec u32)
  base  u32

  whole : u32
  whole =
    -- each bag counts its base once more
    each = 3
    println! \-> "each bag adds {each}"
    it.base + each

main : ()
main = ()
```
