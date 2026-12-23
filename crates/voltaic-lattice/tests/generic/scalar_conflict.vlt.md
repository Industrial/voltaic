# scalar_conflict

Issue #620: each definition below holds one conflict that is the
program's own. Neither side is a type Lattice models loosely: a number, a
`bool`, a `char` and a `str` are never one another, with or without a
reference around them.

```voltaic
double : i32 -> i32
double n = n * 2

called : bool -> i32
called flag = double flag

picked : bool -> i32
picked flag =
  | flag = 1
  | _    = "no"

summed : i32
summed =
  count = 1
  label = "a"
  count + label
```
