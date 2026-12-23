# plain_patterns

A type flows out of a guarded clause's pattern row and a constructor
pattern's payload, in a file with no higher-kinded class.

Industrial/voltaic#207, the follow-up of #204. A pattern row bound nothing
and a constructor pattern gave its payload a fresh hole, so `guarded`,
`radius`, `opened` and `errored` each reached holes and the build refused
them with "cannot infer a signature".

```voltaic
data Shape
  = Circle f64
  | Rect f64 u32

pair : u32 -> (u32, bool)
pair n = (n, n > 2)

make : u32 -> Shape
make n =
  | n > 2 = Circle 1.5
  | _     = Rect 2.0 n

found : u32 -> Option u32
found n =
  | n > 2 = Some n
  | _     = None

parsed : u32 -> Result u32 bool
parsed n =
  | n > 2 = Ok n
  | _     = Err true

guarded n
  | pair n is (m, true) = m
  | _                   = 0

radius n =
  | make n is Circle r = r
  | _                  = 0.0

opened n
  | found n is Some v = v
  | _                 = 0

errored n =
  | parsed n is Err e = e
  | parsed n is Ok _  = false

main : ()
main =
  println! \-> "{(guarded 5)} {(guarded 1)}"
  println! \-> "{(radius 5)} {(radius 1)}"
  println! \-> "{(opened 7)} {(opened 1)}"
  println! \-> "{(errored 1)} {(errored 5)}"
  ()
```
