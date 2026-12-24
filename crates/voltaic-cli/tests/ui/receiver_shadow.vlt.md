# #497's reproduction: a binder named `it` beside field reads

Industrial/voltaic#497 saw `voltaic fmt` rewrite a member's field read as `self.field`,
which #320 retired, when a binder named `it` hid the receiver. This is the shape that
reproduces it: a local `it` in a member that builds a record from the receiver's fields.
Formatting it under 3.1 printed `items = self.items.clone ()`, a file that no longer
parsed. The binder is now refused with `VLT0302` (#516), so no program that builds has
this shape; `run/receiver_shadow_renamed.vlt.md` is the same member with the binder
renamed, which formats and runs.

```voltaic
data Bag
  items (Vec u32)
  base  u32

  whole : Bag
  whole =
    it = 3
    Bag {
      items = items.clone (),
      base = base + it,
    }

main : ()
main = ()
```
