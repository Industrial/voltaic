# An unmarked file, after a newer edition exists

This file states no edition, so it is `4.0`, the surface 4.0.0 froze
([doc 143 §3.4](<../../../../docs/143 - The Workspace and the Freeze.md>)). It binds
`probe`, which `4.0` allows as a name and the test edition reserves. It still builds and
runs with the test edition switched on, which is the freeze's promise: a file marked with an
older edition, or with none, builds after a newer edition exists.

```voltaic
main : ()
main =
  probe = 1
  println! \-> "probe is {probe}"
  ()
```
