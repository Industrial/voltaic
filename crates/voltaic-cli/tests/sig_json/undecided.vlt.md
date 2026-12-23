# undecided

Issue #628: a position Lattice left undecided is `_` in `type`, and the
definition says how many there are. `shout`'s receiver is an unannotated
binder, so the method call defers and neither side is known. `pair` is
free in both parameters, which is a result: its holes stay `?N` and it
carries no `undecided` key. `settled` is fully known.

```voltaic
shout text = text.to_uppercase ()

pair left right = (left, right)

settled : u8 -> u8
settled n = n + 1
```
