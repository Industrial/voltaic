# A store another file fills

The type `user.vlt.md` makes and mutates: `Store.new` returns the type itself, `push` takes
its receiver `&mut`, and `tag` returns a reference to a `Tag`, all of which the sidecar
publishes.

```voltaic
@derive Clone
pub data Tag
  pub n u8

pub data Store
  pub items (Vec u8)
  pub label Tag

  pub push : &mut Self -> u8 -> ()
  push x = items.push x

  pub len : usize
  len = items.len!

  pub tag : &Self -> &Tag
  tag = &label

pub Store.new : Self
Store.new = Store items: Vec.new! label: (Tag n: 0)
```
