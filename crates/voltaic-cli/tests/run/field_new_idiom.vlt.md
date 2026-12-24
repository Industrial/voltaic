# field_new_idiom

#516, run. A binder in a member may not reuse a field's name, because a member with a
receiver reads its fields by bare name. A member **without** a receiver has no fields in
scope, so the constructor idiom `Counter::new count = …`, whose parameter is named like
the field it fills, stays legal and builds what it says. A member with a receiver reads
the same field by its bare name, and a renamed local beside it is its own name.

```voltaic
data Counter
  count u32
  step  u32

  bump : &mut Self -> u32 -> ()
  bump by =
    count_local = by * step
    count += count_local
    ()

Counter::new : u32 -> Counter
Counter::new count = Counter {
  count = count,
  step = 2,
}

main : ()
main =
  mut c = Counter::new 3
  c.bump 5
  println! \-> "{c.count} {c.step}"
  ()
```
