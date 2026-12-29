# The removed `over`

#536's census removed `over` (`docs/DECLINED.md`). It still parses, so `voltaic migrate` can
read it and write the assignment through the place, but anywhere else each use is
`VLT0118`, whose help spells that assignment.

```voltaic
@derive Debug Clone Copy
data Point
  x u32

doubled : u32 -> u32
doubled n = n * 2

main : ()
main =
  mut p = Point {
    x = 1,
  }
  over (.x) doubled p
  println! \-> "{p.x}"
```
