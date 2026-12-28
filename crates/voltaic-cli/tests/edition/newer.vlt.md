# The same body, marked with the test edition

`@!voltaic::edition "test"` puts this file in the test edition, which reserves `probe`, so
the same body as [`older.vlt.md`](older.vlt.md) is refused with the reserved-word diagnostic
on every use. The test edition is read only when `VOLTAIC_TEST_EDITION=1` is set; without it
the marker itself is `VLT0152`.

```voltaic
@!voltaic::edition "test"

main : ()
main =
  probe = 1
  println! \-> "probe is {probe}"
  ()
```
