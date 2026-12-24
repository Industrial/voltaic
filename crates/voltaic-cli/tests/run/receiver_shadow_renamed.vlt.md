# receiver_shadow_renamed

#516 and #497, run. `ui/receiver_shadow.vlt.md` is refused with `VLT0302` because a local
named `it` hides the receiver. This is the same member with the local renamed to `each`,
the spelling #516's migration writes: it builds, it runs, and it is canonical as written:
inside the record literal `voltaic fmt` reads the fields through `it`, never `self`.

```voltaic
@derive Debug
data Bag
  items (Vec u32)
  base  u32

  whole : Bag
  whole =
    each = 3
    Bag {
      items = it.items.clone (),
      base = it.base + each,
    }

main : ()
main =
  bag = Bag {
    items = vec! \-> 1 \-> 2,
    base = 1,
  }
  println! \-> "{(bag.whole ()).base}"
  ()
```
