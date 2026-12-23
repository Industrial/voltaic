# effect_requirements

Industrial/voltaic#46, criterion 1 as the owner reworded it on 2026-12-21:
equal `E` and `R` unify and are written in full; different `R`s are left
to rustc. `load` needs `Db` and `tick` needs `Clock`, and `and_then` wants
one requirement for both, so line 26 is rustc's `E0271`, at `tick`.

Lattice does not refuse this. It fills the holes in `mixed` from what
does unify, `String` for the error and the first effect's `Db` for the
requirement, writes `Eff<u32, String, Db>`, and rustc names the mismatch.
Before split D the conflict left both holes open and the file was
`VLT0168`, which said nothing filled them.

```voltaic
data Eff a e r = Eff a (Option e) (Vec r)
data Db = Db
data Clock = Clock

and_then : Eff a e r -> (a -> Eff b e r) -> Eff b e r
and_then first next = next first.0

load : u32 -> Eff u32 String Db
load n = Eff (n + 1) None (vec! \-> Db)

tick : u32 -> Eff u32 String Clock
tick n = Eff n None (vec! \-> Clock)

mixed : u32 -> Eff u32 _ _
mixed n = and_then (load n) tick

main : ()
main =
  done = mixed 1
  println! \-> "{done.0} {(done.1.is_none ())} {(done.2.len ())}"
  ()
```
