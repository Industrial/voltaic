# A `&mut` only the standard library's signatures prove

[#703](<../../../../../docs/142 - 142 - The Turn to Voltaic 4.md#42-per-crate-at-its-crossing-commit>):
the test runs this page beside `std-sig.txt`, a standard-library sidecar cut down to
`Vec::new`, laid out as `target/voltaic/sigs` beside a `Cargo.lock`. With that sidecar the
inference knows `found` is a `Vec u32` and borrows it `&mut` for `gather`; without it, as on
a clean clone's bootstrap, it does not, so `(&mut found)` stays written. `(&mut kept)` goes:
`kept` is annotated, so the inference borrows it with or without the sidecar.

```voltaic
gather : &mut Vec u32 -> u32 -> ()
gather into n = into.push n

gathered : u32 -> usize
gathered n =
  mut found = Vec::new ()
  gather (&mut found) n
  mut kept : Vec u32 = Vec::new ()
  gather (&mut kept) n
  found.len () + kept.len ()

main =
  print "{gathered 3}"
```
