# positions

Issue #628: where Lattice did not settle a position, the judgement says
so. Each definition below is one case, and the test names what it expects.

```voltaic
shout text = text.to_uppercase ()

pair left right = (left, right)

picked : bool -> i32
picked flag =
  | flag = 1
  | _    = "no"

wide flag = double flag + "a"

both : i32 -> bool
both n = n + 1

double : i32 -> i32
double n = n * 2
```
