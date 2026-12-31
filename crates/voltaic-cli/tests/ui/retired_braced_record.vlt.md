# The retired braced record

A record is built with labels in Voltaic 4 (#515): `Point x: 1 y: 2`, or `Point` with
one `label: value` per line beneath it. The braced construction is `VLT0118`, and
`voltaic migrate --only record` respells it.

```voltaic
data Point
  x i32
  y i32

origin : Point
origin = Point {
  x = 0,
  y = 0,
}
```
