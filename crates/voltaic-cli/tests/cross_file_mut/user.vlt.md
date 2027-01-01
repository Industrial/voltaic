# A store filled in another file

`s` is bound to a sibling file's constructor and stepped by its `&mut self` member, in a
function and in a test, so it is `let mut` in both. `t` is a clone of the `Tag` a sibling's
method returns by reference, and a write to its field makes it `let mut`.

```voltaic
import crate.store.Store

pub filled : u8 -> usize
filled k =
  s = Store.new!
  s.push k
  s.len!

pub relabelled : u8 -> u8
relabelled k =
  s = Store.new!
  t = s.tag!.clone!
  t.n = k
  t.n

test "a store fills"
  s = Store.new!
  s.push 3
  assert_eq s.len! 1
```
