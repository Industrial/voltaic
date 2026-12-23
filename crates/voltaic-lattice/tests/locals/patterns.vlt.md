# Patterns

A program for `locals.rs`, which solves it with Lattice and checks the case its name gives: patterns. The test concerns how the plain walk binds a local to its value's type.

```voltaic
data Shape
  = Circle f64
  | Rect f64 u32

data Tagged a u32

pair : u32 -> (u32, bool)
pair n = (n, n > 2)

make : u32 -> Shape
make n = Rect 1.0 n

pick : &Shape -> &Shape
pick s = s

tag : u32 -> Tagged bool
tag n = Tagged (n > 2) n

found : u32 -> Option u32
found n = Some n

parsed : u32 -> Result u32 bool
parsed n = Ok n

guarded n
  | pair n is (m, true) = m
  | _                   = 0

sides n =
  | make n is Circle _     = 0
  | make n is Rect _ count = count

radius n =
  | make n is Circle r = r
  | _                  = 0.0

borrowed s =
  | pick s is Rect width _ = width
  | _                      = &0.0

untagged n =
  (Tagged flag _) = tag n
  flag

opened n =
  | found n is Some v = v
  | _                 = 0

unwrapped n =
  | parsed n is Ok v  = v
  | parsed n is Err _ = 0

errored n =
  | parsed n is Err e = e
  | parsed n is Ok _  = panic! \-> "ok"

guarded_some n
  | found n is Some v = v
  | _                 = 0

unknown (Some v) = v
unknown _        = 0
```
