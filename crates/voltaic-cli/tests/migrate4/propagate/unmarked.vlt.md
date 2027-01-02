# A call the survey does not see, which propagates armed

`key_line emitted $ &item.kind` is a call of two arguments with its last one after `$`, the
shape of `crates/voltaic-driver/vlt/migrate4/hatch.vlt.md`'s `emitted_item` (#505). The
survey [`propagation_edits`](../../../../voltaic-driver/vlt/discharge.vlt.md) finds no site
to mark in it, yet armed the call propagates, and `key` is the payload the rest of the
function reads. rustc rejects the file as 3.x read it and accepts it armed, so it is read
as already relying on #513's propagation: no `~` is written and the file is reported for
review, where the rewrite used to refuse it as manual.

```voltaic
data Kind
  = Union String
  | Extern

data Hatched
  kind  Kind
  first usize

emitted_item : &[&str] -> &Hatched -> Option (usize, usize)
emitted_item emitted item =
  key   = key_line emitted $ &item.kind
  first = key
  Some (first, key)

key_line : &[&str] -> &Kind -> Option usize
key_line emitted kind = 'done
  it = emitted.iter!.enumerate!
  loop
    Some pair = it.next! else break
    | pair.1.is_empty! =
      break 'done Some pair.0
  None

main : ()
main =
  item = Hatched kind: Extern first: 0
  | emitted_item (&["a", ""]) (&item) is Some n = println "{n.0}"
  | _                                           = ()
  ()
```
