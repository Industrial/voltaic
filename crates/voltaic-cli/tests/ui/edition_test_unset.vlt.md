# The test edition, without the switch that reads it

The test edition exists so the compiler's own tests can exercise the dispatch, and is read
only when `VOLTAIC_TEST_EDITION=1` is set. Without it, `test` is `VLT0152` like any other
edition this voltaic does not read
([doc 143 §3.4](<../../../../docs/143 - The Workspace and the Freeze.md>)).

```voltaic
@!voltaic::edition "test"

main : ()
main =
  ()
```
