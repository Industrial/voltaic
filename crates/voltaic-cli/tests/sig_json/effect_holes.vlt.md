# effect_holes

Industrial/voltaic#46, splits C and D: `Eff a e r` stands in for a
three-parameter effect type, value, error and requirement. Nothing here
names a library. `both` writes only its result type and leaves the error
and the requirement as holes; `chained` has no signature at all. The two
effects each one composes agree on `String` and `Db`, so both parameters
unify, and the generated Rust states `Eff<u32, String, Db>` in full.

```voltaic
data Eff a e r = Eff a (Option e) (Vec r)
data Db = Db

and_then : Eff a e r -> (a -> Eff b e r) -> Eff b e r
and_then first next = next first.0

load : u32 -> Eff u32 String Db
load n = Eff (n + 1) None (vec! \-> Db)

save : u32 -> Eff u32 String Db
save n = Eff (n * 2) None (vec! \-> Db \-> Db)

both : u32 -> Eff u32 _ _
both n = and_then (load n) save

chained n = and_then (both n) load

main : ()
main =
  done = chained 1
  println! \-> "{done.0} {(done.1.is_none ())} {(done.2.len ())}"
  ()
```
